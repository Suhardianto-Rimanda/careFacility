import 'package:app_carefacility/database/API/auth_api.dart';
import 'package:app_carefacility/database/API/location_api.dart';
import 'package:app_carefacility/database/API/report_api.dart';
import 'package:app_carefacility/database/API/user_api.dart';
import 'package:app_carefacility/database/API/lecture_api.dart';
import 'package:app_carefacility/database/API/student_api.dart';

/// =======================================================================
/// DatabaseHelper - Central Access Point for API Services
/// =======================================================================
/// Kelas ini berfungsi sebagai fasad atau titik akses tunggal untuk semua
/// layanan API (Auth, Report, User, Location).
///
/// Tujuannya adalah untuk menyederhanakan cara bagian lain dari aplikasi
/// (seperti halaman UI atau provider state management) berinteraksi dengan API.
/// Daripada membuat instance dari setiap service di banyak tempat, kita
/// cukup membuat satu instance dari DatabaseHelper.
///
class DatabaseHelper {

  /// Instance untuk layanan otentikasi (login, register, logout).
  final AuthService authService;

  /// Instance untuk layanan yang berhubungan dengan laporan (CRUD, stats).
  final ReportService reportService;

  /// Instance untuk layanan manajemen pengguna (khusus Admin).
  final UserService userService;

  /// Instance untuk layanan data lokasi.
  final LocationService locationService;

  /// Instance untuk layanan data mahasiswa.
  final StudentService studentService;

  /// Instance untuk layanan data dosen.
  final LectureService lectureService;

  /// Konstruktor untuk menginisialisasi semua layanan.
  DatabaseHelper()
      : authService = AuthService(),
        reportService = ReportService(),
        userService = UserService(),
        locationService = LocationService(),
        studentService = StudentService(),
        lectureService = LectureService();
}
