import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LectureService {
  final String? _baseUrl = dotenv.env['BASE_URL'];
  final _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getAuthHeaders() async {
    String? token = await _storage.read(key: 'auth_token');
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// [CREATE] Membuat profil mahasiswa baru.
  Future<Map<String, dynamic>> createLectureProfile({
    required String name,
    required String nidn,
    required String department,
    required String phoneNumber,
  }) async {
    final headers = await _getAuthHeaders();
    final body = jsonEncode({
      'name_lecture': name,
      'NIDN': nidn,
      'department': department,
      'phone_number': phoneNumber,
    });

    final response = await http.post(
      Uri.parse('$_baseUrl/lecturer-profile'),
      headers: headers,
      body: body,
    );

    return jsonDecode(response.body);
  }

  /// [UPDATE] Mengupdate profil dosen
  Future<Map<String, dynamic>> updateLectureProfile({
    required int lectureId, // ID dari tabel lectures
    required String name,
    required String nidn,
    required String department,
    required String phoneNumber,
  }) async {
    final headers = await _getAuthHeaders();
    final body = jsonEncode({
      'name_lecture': name,
      'NIDN': nidn, // NIDN tidak bisa diubah, tapi tetap dikirim untuk validasi
      'department': department,
      'phone_number': phoneNumber,
    });

    // Asumsikan endpoint di Laravel adalah 'PUT /api/lecturer-profile/{id}'
    final response = await http.put(
      Uri.parse('$_baseUrl/lecturer-profile/$lectureId'),
      headers: headers,
      body: body,
    );

    return jsonDecode(response.body);
  }
}
