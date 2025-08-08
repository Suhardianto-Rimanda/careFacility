import 'dart:convert';
import 'dart:io';
import 'package:app_carefacility/database/model/ReportModel.dart'; // Sesuaikan dengan path model Anda
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ReportService {
  final String? _baseUrl = dotenv.env['BASE_URL'];
  final _storage = const FlutterSecureStorage();

  // Helper untuk mendapatkan header yang sudah berisi token otentikasi
  Future<Map<String, String>> _getAuthHeaders({bool isJson = true}) async {
    String? token = await _storage.read(key: 'auth_token');
    Map<String, String> headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    if (isJson) {
      headers['Content-Type'] = 'application/json; charset=UTF-8';
    }
    return headers;
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final headers = await _getAuthHeaders();
    final response = await http.get(Uri.parse('$_baseUrl/admin/dashboard-stats'), headers: headers);

    if (response.statusCode == 200) {
      // Langsung parse dan kembalikan seluruh body JSON
      return jsonDecode(response.body);
    } else {
      // Lempar exception dengan pesan yang lebih jelas
      throw Exception('Gagal memuat statistik laporan. Status: ${response.statusCode}');
    }
  }

  /// [READ] Mengambil daftar laporan dengan filter.
  /// Admin bisa filter semua laporan. Pengguna lain hanya melihat laporannya sendiri.
  Future<List<ReportModel>> getReports({String? status, String? date}) async {
    Map<String, String> queryParams = {};
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    if (date != null && date.isNotEmpty) queryParams['date'] = date;

    final uri = Uri.parse('$_baseUrl/reports').replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final headers = await _getAuthHeaders();
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      List<dynamic> reportListJson = responseBody['data'];
      return reportListJson.map((json) => ReportModel.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat laporan');
    }
  }

  /// [CREATE] Membuat laporan baru dengan dukungan upload gambar.
  Future<Map<String, dynamic>> createReport({
    required String title,
    required String description,
    required int idLocation,
    File? imageFile,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/reports'));
    request.headers.addAll(await _getAuthHeaders(isJson: false));

    // Menambahkan field ke request
    request.fields['title'] = title;
    request.fields['description'] = description;
    request.fields['id_location'] = idLocation.toString();

    // Menambahkan file gambar jika ada
    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }

    // --- LOGGING DI SISI FLUTTER ---
    print('--- SENDING CREATE REPORT REQUEST ---');
    print('URL: ${request.url}');
    print('Headers: ${request.headers}');
    print('Fields: ${request.fields}');
    if (imageFile != null) {
      print('File Path: ${imageFile.path}');
      print('File Length: ${await imageFile.length()} bytes');
    } else {
      print('File Path: No file attached');
    }
    print('------------------------------------');

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      // --- LOGGING RESPON DARI SERVER ---
      print('--- RECEIVED RESPONSE ---');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('-------------------------');

      return jsonDecode(response.body);
    } catch (e) {
      print('--- REQUEST FAILED ---');
      print('Error sending request: $e');
      print('----------------------');
      rethrow; // Lempar kembali error agar UI bisa menanganinya
    }
  }



  /// [UPDATE] Mengedit laporan dengan dukungan upload gambar.
  Future<Map<String, dynamic>> updateReport({
    required int reportId,
    required String title,
    required String description,
    File? imageFile,
  }) async {
    // Langsung gunakan POST, tidak perlu _method lagi
    var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/reports/$reportId'));
    request.headers.addAll(await _getAuthHeaders(isJson: false));

    request.fields['title'] = title;
    request.fields['description'] = description;

    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    return jsonDecode(response.body);
  }

  /// [UPDATE - ADMIN] Memverifikasi atau menolak laporan.
  Future<Map<String, dynamic>> verifyReport({
    required int reportId,
    required String newStatus, // 'Verified' atau 'Rejected'
  }) async {
    final headers = await _getAuthHeaders();
    final body = jsonEncode({'status': newStatus});

    final response = await http.put(
      Uri.parse('$_baseUrl/reports/$reportId'),
      headers: headers,
      body: body,
    );
    return jsonDecode(response.body);
  }

  /// [DELETE] Menghapus laporan.
  Future<void> deleteReport({required int reportId}) async {
    final headers = await _getAuthHeaders();
    final response = await http.delete(
      Uri.parse('$_baseUrl/reports/$reportId'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Gagal menghapus laporan.');
    }
  }

  /// [STATS - ADMIN] Mendapatkan statistik laporan
  Future<Map<String, dynamic>> getReportStats({required String groupBy}) async {
    final uri = Uri.parse('$_baseUrl/admin/reports/stats').replace(queryParameters: {'group_by': groupBy});
    final headers = await _getAuthHeaders();
    final response = await http.get(uri, headers: headers);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal memuat statistik laporan');
    }
  }
}
