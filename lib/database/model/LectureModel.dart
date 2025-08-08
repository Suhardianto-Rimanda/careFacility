class LectureModel {
  final int idLecture;
  final int idUser;
  final String nameLecture;
  final String nidnLecture;
  final String departmentLecture;
  final String? phoneLecture;

  LectureModel({
    required this.idLecture,
    required this.idUser,
    required this.nameLecture,
    required this.nidnLecture,
    required this.departmentLecture,
    this.phoneLecture,
  });

  // Salin objek dengan data baru
  LectureModel copyWith({
    String? nameLecture,
    String? departmentLecture,
    String? phoneLecture,
  }) {
    return LectureModel(
      idLecture: idLecture,
      idUser: idUser,
      nidnLecture: nidnLecture, // NIDN tidak bisa diubah
      nameLecture: nameLecture ?? this.nameLecture,
      departmentLecture: departmentLecture ?? this.departmentLecture,
      phoneLecture: phoneLecture ?? this.phoneLecture,
    );
  }

  factory LectureModel.fromJson(Map<String, dynamic> json) {
    return LectureModel(
      idLecture: json['id'],
      idUser: json['id_user'],
      nameLecture: json['name_lecture'],
      nidnLecture: json['NIDN'],
      departmentLecture: json['department'],
      phoneLecture: json['phone_number'],
    );
  }
}
