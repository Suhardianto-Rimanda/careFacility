class StudentModel {
  final int idStudent;
  final int idUser;
  final String nameStudent;
  final String nimStudent;
  final String majorStudent;
  final String entryYearStudent; // Diubah ke String untuk konsistensi
  final String? phoneStudent;

  StudentModel({
    required this.idStudent,
    required this.idUser,
    required this.nameStudent,
    required this.nimStudent,
    required this.majorStudent,
    required this.entryYearStudent,
    this.phoneStudent,
  });

  // Salin objek dengan data baru
  StudentModel copyWith({
    String? nameStudent,
    String? majorStudent,
    String? entryYearStudent,
    String? phoneStudent,
  }) {
    return StudentModel(
      idStudent: idStudent,
      idUser: idUser,
      nimStudent: nimStudent, // NIM tidak bisa diubah
      nameStudent: nameStudent ?? this.nameStudent,
      majorStudent: majorStudent ?? this.majorStudent,
      entryYearStudent: entryYearStudent ?? this.entryYearStudent,
      phoneStudent: phoneStudent ?? this.phoneStudent,
    );
  }

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      idStudent: json['id'],
      idUser: json['id_user'],
      nameStudent: json['name_student'],
      nimStudent: json['NIM'],
      majorStudent: json['major'],
      // Pastikan entry_year di-handle sebagai string
      entryYearStudent: json['entry_year'].toString(),
      phoneStudent: json['phone_number'],
    );
  }
}
