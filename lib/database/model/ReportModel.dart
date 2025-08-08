import 'UserModel.dart';
import 'LocationModel.dart';

class ReportModel {
  final int idReport;
  final String titleReport;
  final String descReport;
  final String? imageReport;
  final String statusReport;
  final DateTime? verifiedAt;
  final DateTime createdAt;
  final UserModel? userReport;
  final LocationModel? locationReport;

  ReportModel({
    required this.idReport,
    required this.titleReport,
    required this.descReport,
    this.imageReport,
    required this.statusReport,
    this.verifiedAt,
    required this.createdAt,
    this.userReport,
    this.locationReport,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      idReport: json['id'] ?? 0, // Beri nilai default jika id null

      // --- PERBAIKAN UTAMA DI SINI ---
      // Jika data dari API null, gunakan nilai default di sebelah kanan '??'
      titleReport: json['title'] ?? 'Tanpa Judul',
      descReport: json['description'] ?? 'Tidak ada deskripsi.',
      imageReport: json['image'], // Ini sudah aman karena tipenya String? (nullable)
      statusReport: json['status'] ?? 'Unknown',

      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at']) // Gunakan tryParse agar lebih aman
          : null,

      // Beri nilai default jika created_at null untuk menghindari crash
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),

      userReport: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : null,
      locationReport: json['location'] != null
          ? LocationModel.fromJson(json['location'])
          : null,
    );
  }
}
