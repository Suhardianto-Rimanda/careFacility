import 'dart:convert';
import 'package:app_carefacility/database/model/UserModel.dart'; // Sesuaikan dengan path model Anda
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UserService {
  final String? _baseUrl = dotenv.env['BASE_URL'];
  final _storage = const FlutterSecureStorage();

  // Helper untuk mendapatkan header yang sudah berisi token otentikasi
  Future<Map<String, String>> _getAuthHeaders() async {
    String? token = await _storage.read(key: 'auth_token');
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// [READ] Mengambil semua pengguna (Hanya Admin)
  Future<List<UserModel>> getAllUsers() async {
    final headers = await _getAuthHeaders();
    final response = await http.get(Uri.parse('$_baseUrl/users'), headers: headers);

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      List<dynamic> userListJson = responseBody['data'];
      return userListJson.map((json) => UserModel.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data pengguna');
    }
  }

// Tambahan: Fungsi lain untuk manajemen user bisa ditambahkan di sini
// Misalnya: updateUserRole, deleteUser, dsb.
}
