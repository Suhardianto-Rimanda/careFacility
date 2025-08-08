import 'StudentModel.dart';
import 'LectureModel.dart';

class UserModel {
  final int idUser;
  final String nameUser;
  final String emailUser;
  final String roleUser;
  final DateTime? emailVerifiedAt;
  final StudentModel? studentProfile;
  final LectureModel? lectureProfile;

  UserModel({
    required this.idUser,
    required this.nameUser,
    required this.emailUser,
    required this.roleUser,
    this.emailVerifiedAt,
    this.studentProfile,
    this.lectureProfile,
  });

  UserModel copyWith({
    String? nameUser,
    StudentModel? studentProfile,
    LectureModel? lectureProfile,
  }) {
    return UserModel(
      idUser: idUser,
      emailUser: emailUser,
      roleUser: roleUser,
      emailVerifiedAt: emailVerifiedAt,
      nameUser: nameUser ?? this.nameUser,
      studentProfile: studentProfile ?? this.studentProfile,
      lectureProfile: lectureProfile ?? this.lectureProfile,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUser: json['id'] ?? 0,

      // --- PERBAIKAN UTAMA DI SINI ---
      // Memberikan nilai default jika data dari API null
      nameUser: json['name'] ?? 'Nama Tidak Ditemukan',
      emailUser: json['email'] ?? 'email@tidakditemukan.com',
      roleUser: json['role'] ?? 'Unknown',

      emailVerifiedAt: json['email_verified_at'] != null
          ? DateTime.tryParse(json['email_verified_at'])
          : null,
      studentProfile: json['student'] != null
          ? StudentModel.fromJson(json['student'])
          : null,
      lectureProfile: json['lecture'] != null
          ? LectureModel.fromJson(json['lecture'])
          : null,
    );
  }
}
