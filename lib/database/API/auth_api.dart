import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:app_carefacility/database/model/UserModel.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  // Mengambil BASE_URL dari file .env
  final String? _baseUrl = dotenv.env['BASE_URL'];

  // Instance untuk menyimpan data sensitif (token) dengan aman
  final _storage = const FlutterSecureStorage();

  // Header default untuk request JSON
  final Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
  };

  // --- Metode Manajemen Token ---

  // Fungsi internal untuk menyimpan token ke Secure Storage
  Future<void> _persistToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  // Fungsi publik untuk mendapatkan token yang tersimpan
  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // Fungsi publik untuk menghapus token saat logout
  Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // --- Metode API Autentikasi ---

  /// Menghubungi endpoint /register di API
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: _headers,
      body: jsonEncode(<String, String>{
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'role': role,
      }),
    );

    final responseBody = jsonDecode(response.body);

    // Jika registrasi sukses (status 201), simpan token secara otomatis
    if (response.statusCode == 201 && responseBody['success'] == true) {
      String token = responseBody['data']['token'];
      await _persistToken(token);
    }

    return responseBody;
  }

  // Memvalidasi token dan mengambil data profil pengguna.
  Future<UserModel?> getUserProfile() async {
    String? token = await getToken();
    if (token == null) return null;

    final response = await http.get(
      Uri.parse('$_baseUrl/user'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      if (responseBody['success'] == true) {
        // Jika sukses, parse data user dan kembalikan sebagai objek UserModel
        return UserModel.fromJson(responseBody['user']);
      }
    }
    // Jika token tidak valid atau ada error, kembalikan null
    return null;
  }

  /// Menghubungi endpoint /login di API
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: _headers,
      body: jsonEncode(<String, String>{
        'email': email,
        'password': password,
      }),
    );

    final responseBody = jsonDecode(response.body);

    // Jika login sukses (status 200), simpan token secara otomatis
    if (response.statusCode == 200 && responseBody['success'] == true) {
      String token = responseBody['data']['token'];
      await _persistToken(token);
    }

    return responseBody;
  }

  /// Menghubungi endpoint /logout di API
  Future<void> logout() async {
    String? token = await getToken();

    // Jika tidak ada token, tidak perlu melakukan apa-apa
    if (token == null) return;

    await http.post(
      Uri.parse('$_baseUrl/logout'),
      headers: {
        ..._headers, // Menggabungkan header default
        'Authorization': 'Bearer $token',
      },
    );

    // Hapus token dari storage setelah request logout, terlepas dari respon server
    await deleteToken();
  }
}
