import 'package:app_carefacility/auth/auth_wrapper.dart';
import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/database/model/ReportModel.dart';
import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'graph_screen.dart';
import 'report_screen.dart';
import 'user_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Gunakan satu instance DatabaseHelper untuk semua panggilan API
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // State untuk menyimpan data dan status loading
  late Future<List<ReportModel>> _reportsFuture;
  int _pendingReportsCount = 0;

  @override
  void initState() {
    super.initState();
    // Panggil _fetchData saat pertama kali widget dibuat
    _reportsFuture = _fetchData();
  }

  /// Mengambil semua data yang diperlukan untuk dashboard
  Future<List<ReportModel>> _fetchData() async {
    try {
      // Mengambil semua laporan untuk menghitung yang pending
      final allReports = await _dbHelper.reportService.getReports();
      if (mounted) {
        setState(() {
          _pendingReportsCount = allReports.where((r) => r.statusReport.toLowerCase() == 'pending').length;
        });
      }

      // Mengambil laporan hari ini untuk ditampilkan di daftar
      String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      return await _dbHelper.reportService.getReports(date: today);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error memuat data: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
      // Kembalikan list kosong jika terjadi error
      return [];
    }
  }

  /// Fungsi logout yang memanggil provider
  void _logout() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.logout();

    if (mounted) {
      // Kembali ke pintu gerbang utama, menghapus semua rute sebelumnya
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthWrapper()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dapatkan nama admin dari UserProvider
    final adminName = context.watch<UserProvider>().user?.nameUser ?? 'Admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _reportsFuture = _fetchData();
          });
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header Selamat Datang ---
              Text('Selamat Datang,', style: Theme.of(context).textTheme.titleMedium),
              Text(adminName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),

              // --- Kartu Statistik ---
              _buildStatsCards(),
              const SizedBox(height: 24),

              // --- Menu Utama ---
              Text('Menu Utama', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildMainMenu(context),
              const SizedBox(height: 24),

              // --- Daftar Laporan Hari Ini ---
              Text('Laporan Hari Ini', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTodaysReportsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return FutureBuilder<List<ReportModel>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          int totalToday = snapshot.hasData ? snapshot.data!.length : 0;
          return Row(
            children: [
              Expanded(child: _StatCard(title: 'Laporan Hari Ini', value: totalToday.toString(), icon: Icons.today, color: Colors.blue)),
              const SizedBox(width: 16),
              Expanded(child: _StatCard(title: 'Menunggu Verifikasi', value: _pendingReportsCount.toString(), icon: Icons.hourglass_top, color: Colors.orange)),
            ],
          );
        }
    );
  }

  Widget _buildMainMenu(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _MenuItem(title: 'Grafik', icon: Icons.bar_chart, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GraphScreen()))),
        _MenuItem(title: 'Laporan', icon: Icons.assignment, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportScreen()))),
        _MenuItem(title: 'Pengguna', icon: Icons.people, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserScreen()))),
      ],
    );
  }

  Widget _buildTodaysReportsList() {
    return FutureBuilder<List<ReportModel>>(
      future: _reportsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Gagal memuat laporan: ${snapshot.error}'));
        }
        final reports = snapshot.data;
        if (reports == null || reports.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text('Tidak ada laporan untuk hari ini.', style: TextStyle(color: Colors.grey)),
            ),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reports.length,
          itemBuilder: (context, index) {
            final report = reports[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColorLight,
                  child: Text(
                    report.userReport?.nameUser[0].toUpperCase() ?? '?',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                  ),
                ),
                title: Text(report.titleReport, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('Oleh: ${report.userReport?.nameUser ?? 'N/A'}'),
                trailing: Text(DateFormat('HH:mm').format(report.createdAt)),
              ),
            );
          },
        );
      },
    );
  }
}

// --- Widget Helper untuk UI yang lebih bersih ---

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuItem({required this.title, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 40, color: Theme.of(context).primaryColor),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
