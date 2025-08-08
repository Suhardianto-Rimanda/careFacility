import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/database/model/ReportModel.dart';
import 'package:app_carefacility/screens/shared/detail_report.dart';
import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<Map<String, List<ReportModel>>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _fetchData();
  }

  /// Mengambil semua data yang diperlukan untuk halaman ini secara bersamaan
  Future<Map<String, List<ReportModel>>> _fetchData() async {
    try {
      // Mengambil laporan yang diverifikasi dan laporan milik user sendiri
      final results = await Future.wait([
        _dbHelper.reportService.getReports(status: 'Verified'),
        _dbHelper.reportService.getReports(),
      ]);
      return {
        'verified': results[0],
        'myReports': results[1],
      };
    } catch (e) {
      throw Exception('Gagal memuat data: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ambil nama pengguna dari UserProvider
    final userName = context.watch<UserProvider>().user?.nameUser ?? 'Pengguna';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _dataFuture = _fetchData();
          });
        },
        child: FutureBuilder<Map<String, List<ReportModel>>>(
          future: _dataFuture,
          builder: (context, snapshot) {
            // Tampilkan loading indicator selagi menunggu data
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            // Tampilkan pesan error jika terjadi kesalahan
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            // Tampilkan pesan jika tidak ada data
            if (!snapshot.hasData) {
              return const Center(child: Text('Tidak ada data.'));
            }

            final verifiedReports = snapshot.data!['verified'] ?? [];
            final myReports = snapshot.data!['myReports'] ?? [];
            // Ambil laporan terbaru milik pengguna
            final myLatestReport = myReports.isNotEmpty ? myReports.first : null;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // --- Kartu Sambutan ---
                _buildWelcomeCard(context, userName),
                const SizedBox(height: 24),

                // --- Kartu Laporan Terakhir ---
                Text('Laporan Terakhir Anda', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildMyLatestReportCard(context, myLatestReport),
                const SizedBox(height: 24),

                // --- Daftar Laporan Terverifikasi ---
                Text('Laporan Terverifikasi Terbaru', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildVerifiedReportsList(verifiedReports),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, String userName) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Theme.of(context).primaryColor,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo,', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
            Text(userName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            const Text(
              'Laporkan setiap kerusakan fasilitas demi kenyamanan bersama.',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyLatestReportCard(BuildContext context, ReportModel? report) {
    if (report == null) {
      return const Card(child: ListTile(title: Text('Belum ada laporan')));
    }
    return Card(
      child: ListTile(
        leading: _getStatusIcon(report.statusReport),
        title: Text(report.titleReport, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Status: ${report.statusReport}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailReportScreen(report: report))),
      ),
    );
  }

  Widget _buildVerifiedReportsList(List<ReportModel> reports) {
    if (reports.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text('Belum ada laporan terverifikasi.')));
    }
    return ListView.builder(
      itemCount: reports.length > 5 ? 5 : reports.length, // Batasi 5 laporan terbaru
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final report = reports[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.green),
            title: Text(report.titleReport, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('Oleh: ${report.userReport?.nameUser ?? 'N/A'}'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailReportScreen(report: report))),
          ),
        );
      },
    );
  }

  Widget _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return const Icon(Icons.hourglass_top, color: Colors.orange);
      case 'verified': return const Icon(Icons.check_circle, color: Colors.green);
      case 'rejected': return const Icon(Icons.cancel, color: Colors.red);
      default: return const Icon(Icons.help_outline, color: Colors.grey);
    }
  }
}
