import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StudentService {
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
  Future<Map<String, dynamic>> createStudentProfile({
    required String name,
    required String nim,
    required String major,
    required String entryYear,
    String? phoneNumber,
  }) async {
    final headers = await _getAuthHeaders();
    final body = jsonEncode({
      'name_student': name,
      'NIM': nim,
      'major': major,
      'entry_year': entryYear,
      'phone_number': phoneNumber,
    });

    final response = await http.post(
      Uri.parse('$_baseUrl/student-profile'),
      headers: headers,
      body: body,
    );

    return jsonDecode(response.body);
  }


  /// [UPDATE] Mengupdate profil mahasiswa yang sudah ada.
  Future<Map<String, dynamic>> updateStudentProfile({
    required int studentId,
    required String name,
    required String major,
    required String entryYear,
    required String phoneNumber,
  }) async {
    final headers = await _getAuthHeaders();
    final body = jsonEncode({
      'name_student': name,
      'major': major,
      'entry_year': entryYear,
      'phone_number': phoneNumber,
    });

    final response = await http.put(
      Uri.parse('$_baseUrl/student-profile/$studentId'),
      headers: headers,
      body: body,
    );

    return jsonDecode(response.body);
  }
}
