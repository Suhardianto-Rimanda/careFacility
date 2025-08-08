class LocationModel {
  final int idLocation;
  final String nameLocation;
  final String? catLocation;
  final String? descLocation;

  LocationModel({
    required this.idLocation,
    required this.nameLocation,
    this.catLocation,
    this.descLocation,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      idLocation: json['id'] ?? 0,
      // --- PERBAIKAN DI SINI ---
      nameLocation: json['name_location'] ?? 'Lokasi Tidak Diketahui',
      catLocation: json['category'],
      descLocation: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': idLocation,
      'name_location': nameLocation,
      'category': catLocation,
      'description': descLocation,
    };
  }
}
