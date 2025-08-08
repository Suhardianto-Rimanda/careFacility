import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/database/model/ReportModel.dart';
import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DetailReportScreen extends StatefulWidget {
  final ReportModel report;

  const DetailReportScreen({super.key, required this.report});

  @override
  State<DetailReportScreen> createState() => _DetailReportScreenState();
}

class _DetailReportScreenState extends State<DetailReportScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isProcessing = false;

  /// Fungsi untuk admin memverifikasi atau menolak laporan
  Future<void> _updateReportStatus(String newStatus) async {
    setState(() => _isProcessing = true);
    try {
      await _dbHelper.reportService.verifyReport(
        reportId: widget.report.idReport,
        newStatus: newStatus,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Laporan berhasil diubah menjadi $newStatus'),
          backgroundColor: Colors.green,
        ));
        // Kirim 'true' kembali untuk menandakan ada perubahan
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal mengubah status: ${e.toString()}'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dapatkan peran pengguna saat ini dari provider
    final userRole = context.watch<UserProvider>().user?.roleUser;
    final bool isAdmin = userRole == 'Admin';
    final bool canAdminAct = isAdmin && widget.report.statusReport == 'Pending';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tampilkan gambar jika ada
            if (widget.report.imageReport != null)
              Image.network(
                widget.report.imageReport!, // Asumsikan URL lengkap dari API
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 250,
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey, size: 50),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul Laporan
                  Text(
                    widget.report.titleReport,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Detail Laporan dalam Card
                  _buildDetailsCard(context),

                  const SizedBox(height: 24),

                  // Tombol Aksi Khusus Admin
                  if (canAdminAct)
                    _buildAdminActionButtons(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context) {
    final localCreatedAt = widget.report.createdAt.toLocal();
    final formattedCreatedAt = DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(localCreatedAt);

    final localVerifiedAt = widget.report.verifiedAt?.toLocal();
    final formattedVerifiedAt = localVerifiedAt != null ? DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(localVerifiedAt) : null;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            _buildDetailRow(
              context,
              icon: Icons.label_important_outline,
              title: 'Status',
              contentWidget: Chip(
                label: Text(widget.report.statusReport),
                backgroundColor: _getStatusColor(widget.report.statusReport).withOpacity(0.2),
                labelStyle: TextStyle(color: _getStatusColor(widget.report.statusReport), fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(),
            _buildDetailRow(context, icon: Icons.location_on_outlined, title: 'Lokasi', content: widget.report.locationReport?.nameLocation ?? 'N/A'),
            const Divider(),
            _buildDetailRow(context, icon: Icons.person_outline, title: 'Pelapor', content: widget.report.userReport?.nameUser ?? 'N/A'),
            const Divider(),
            _buildDetailRow(context, icon: Icons.calendar_today_outlined, title: 'Waktu Laporan', content: formattedCreatedAt),
            if (formattedVerifiedAt != null) ...[
              const Divider(),
              _buildDetailRow(context, icon: Icons.verified_user_outlined, title: 'Waktu Verifikasi', content: formattedVerifiedAt),
            ],
            const Divider(),
            _buildDescriptionSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, {required IconData icon, required String title, String? content, Widget? contentWidget}) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: contentWidget ?? Text(content ?? '', style: Theme.of(context).textTheme.bodyLarge),
    );
  }

  Widget _buildDescriptionSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notes_outlined, color: Theme.of(context).primaryColor),
              const SizedBox(width: 16),
              const Text('Deskripsi Lengkap', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.report.descReport,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminActionButtons() {
    return _isProcessing
        ? const Center(child: CircularProgressIndicator())
        : Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Aksi Admin',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => _updateReportStatus('Verified'),
          icon: const Icon(Icons.check_circle),
          label: const Text('Verifikasi Laporan'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () => _updateReportStatus('Rejected'),
          icon: const Icon(Icons.cancel),
          label: const Text('Tolak Laporan'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange.shade700;
      case 'verified': return Colors.green.shade700;
      case 'rejected': return Colors.red.shade700;
      default: return Colors.grey.shade700;
    }
  }
}
