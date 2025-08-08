import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/database/model/ReportModel.dart';
import 'package:app_carefacility/screens/shared/make_report_page.dart';
import 'package:app_carefacility/screens/shared/detail_report.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<ReportModel>> _myReportsFuture;

  @override
  void initState() {
    super.initState();
    // Ambil laporan milik user saat ini
    _myReportsFuture = _dbHelper.reportService.getReports();
  }

  // Fungsi untuk memuat ulang data dari API
  Future<void> _refreshReports() async {
    setState(() {
      _myReportsFuture = _dbHelper.reportService.getReports();
    });
  }

  // Fungsi untuk menghapus laporan
  void _deleteReport(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Laporan'),
        content: const Text('Apakah Anda yakin ingin menghapus laporan ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await _dbHelper.reportService.deleteReport(reportId: id);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan berhasil dihapus!'), backgroundColor: Colors.green));
                _refreshReports();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Fungsi untuk navigasi ke halaman form
  void _navigateToForm({ReportModel? report}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateEditReportScreen(report: report),
      ),
    );
    // Jika ada perubahan (hasil 'true'), muat ulang data
    if (result == true) {
      _refreshReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Saya')),
      body: RefreshIndicator(
        onRefresh: _refreshReports,
        child: FutureBuilder<List<ReportModel>>(
          future: _myReportsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final reports = snapshot.data;
            if (reports == null || reports.isEmpty) {
              return const Center(child: Text('Anda belum membuat laporan.\nTekan tombol + untuk memulai.', textAlign: TextAlign.center));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];
                final canModify = report.statusReport.toLowerCase() == 'pending';
                final localCreatedAt = report.createdAt.toLocal();
                final formattedDate = DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(localCreatedAt);
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: _getStatusIcon(report.statusReport),
                    title: Text(report.titleReport, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(formattedDate),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailReportScreen(report: report))),
                    trailing: canModify
                        ? Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.orange), onPressed: () => _navigateToForm(report: report)),
                      IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteReport(report.idReport)),
                    ])
                        : null,
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(),
        label: const Text('Buat Laporan'),
        icon: const Icon(Icons.add),
      ),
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
