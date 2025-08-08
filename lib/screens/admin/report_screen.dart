import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/database/model/ReportModel.dart';
import 'package:app_carefacility/screens/shared/detail_report.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<ReportModel>> _reportsFuture;

  // State untuk filter
  DateTime? _selectedDate;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  void _fetchReports() {
    setState(() {
      _reportsFuture = _dbHelper.reportService.getReports(
        date: _selectedDate != null ? DateFormat('yyyy-MM-dd').format(_selectedDate!) : null,
        status: _selectedStatus,
      );
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _fetchReports();
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedDate = null;
      _selectedStatus = null;
      _fetchReports();
    });
  }

  Future<void> _printReport(ReportModel report) async {
    // 1. Ambil data gambar dari URL
    Uint8List? imageBytes;
    if (report.imageReport != null && report.imageReport!.isNotEmpty) {
      try {
        final response = await http.get(Uri.parse(report.imageReport!));
        if (response.statusCode == 200) {
          imageBytes = response.bodyBytes;
        }
      } catch (e) {
        print("Gagal mengunduh gambar: $e");
      }
    }

    // 2. Siapkan data waktu lokal
    final localCreatedAt = report.createdAt.toLocal();
    final localVerifiedAt = report.verifiedAt?.toLocal();

    // 3. Buat dokumen PDF
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // --- Header Dokumen ---
              pw.Header(
                  level: 0,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Detail Laporan Kerusakan', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 24)),
                      pw.Text('careFacility', style: pw.TextStyle(color: PdfColors.grey, fontStyle: pw.FontStyle.italic)),
                    ],
                  )
              ),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 20),

              // --- Konten Utama (Detail dan Gambar) ---
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // --- Kolom Kiri: Detail Teks ---
                  pw.Expanded(
                    flex: 2, // Beri ruang lebih banyak untuk teks
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow('Judul Laporan', report.titleReport),
                        _buildDetailRow('Lokasi', report.locationReport?.nameLocation ?? 'N/A'),
                        _buildDetailRow('Pelapor', '${report.userReport?.nameUser ?? 'N/A'} (${report.userReport?.roleUser})'),
                        _buildDetailRow('Waktu Laporan', DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(localCreatedAt)),
                        _buildDetailRow('Status', report.statusReport.toUpperCase()),
                        if (localVerifiedAt != null)
                          _buildDetailRow('Waktu Verifikasi', DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(localVerifiedAt)),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 20),
                  // --- Kolom Kanan: Gambar Bukti ---
                  pw.Expanded(
                    flex: 3, // Beri ruang lebih banyak untuk gambar
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Foto Bukti:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 5),
                        // Cek jika gambar berhasil diunduh
                        imageBytes != null
                            ? pw.Container(
                          height: 180, // Sesuaikan tinggi sesuai kebutuhan
                          child: pw.Image(pw.MemoryImage(imageBytes), fit: pw.BoxFit.contain),
                        )
                            : pw.Container(
                          height: 180,
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColors.grey, width: 1),
                            color: PdfColors.grey100,
                          ),
                          child: pw.Center(child: pw.Text('Tidak ada gambar')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.Divider(height: 30),

              // --- Bagian Deskripsi ---
              pw.Text('Deskripsi Lengkap:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              pw.SizedBox(height: 5),
              pw.Paragraph(
                text: report.descReport,
                style: const pw.TextStyle(lineSpacing: 5),
              ),
            ],
          );
        },
      ),
    );
    // 4. Tampilkan pratinjau print
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => doc.save());
  }

  // Helper untuk membuat baris detail di PDF
  pw.Widget _buildDetailRow(String title, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 100, // Lebar tetap untuk label
            child: pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          ),
          pw.Text(': '),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Semua Laporan')),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _fetchReports(),
              child: FutureBuilder<List<ReportModel>>(
                future: _reportsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final reports = snapshot.data;
                  if (reports == null || reports.isEmpty) {
                    return const Center(child: Text('Tidak ada laporan yang cocok dengan filter.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: reports.length,
                    itemBuilder: (context, index) {
                      final report = reports[index];
                      final localCreatedAt = report.createdAt.toLocal();
                      final formattedDate = DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(localCreatedAt);
                      return Card(
                        child: ListTile(
                          leading: _getStatusIcon(report.statusReport),
                          title: Text(report.titleReport, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('Oleh: ${report.userReport?.nameUser ?? formattedDate}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.print_outlined),
                            onPressed: () => _printReport(report),
                          ),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => DetailReportScreen(report: report)));
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_selectedDate == null ? 'Pilih Tanggal' : DateFormat('dd/MM/yyyy').format(_selectedDate!)),
                  onPressed: () => _selectDate(context),
                ),
              ),
              const SizedBox(width: 8),
              if (_selectedDate != null || _selectedStatus != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clearFilters,
                  tooltip: 'Hapus Filter',
                )
            ],
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Pending', label: Text('Pending')),
              ButtonSegment(value: 'Verified', label: Text('Verified')),
              ButtonSegment(value: 'Rejected', label: Text('Rejected')),
            ],
            selected: _selectedStatus != null ? {_selectedStatus!} : {},
            // --- PERBAIKAN DI SINI ---
            // Izinkan seleksi kosong (tidak ada yang dipilih)
            emptySelectionAllowed: true,
            onSelectionChanged: (newSelection) {
              setState(() {
                // Jika set kosong, _selectedStatus menjadi null. Jika ada isi, ambil item pertama.
                _selectedStatus = newSelection.isEmpty ? null : newSelection.first;
                _fetchReports();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Icon(Icons.hourglass_top, color: Colors.orange);
      case 'verified':
        return const Icon(Icons.check_circle, color: Colors.green);
      case 'rejected':
        return const Icon(Icons.cancel, color: Colors.red);
      default:
        return const Icon(Icons.help_outline, color: Colors.grey);
    }
  }
}
