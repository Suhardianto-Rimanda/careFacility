import 'package:flutter/material.dart';
import 'package:app_carefacility/database/API/auth_api.dart';
import 'package:app_carefacility/database/model/UserModel.dart';
import 'package:app_carefacility/database/model/StudentModel.dart';
import 'package:app_carefacility/database/model/LectureModel.dart';

class UserProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  String? _token;
  bool _isLoading = false;

  // --- Getters ---
  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null && _user != null;

  // --- Methods ---

  /// Mencoba login pengguna dan langsung mengambil profil lengkap.
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final response = await _authService.login(email: email, password: password);

      if (response['success'] == true) {
        // --- PERBAIKAN DI SINI ---
        // Baris ini dihapus karena _authService.login() sudah menyimpan token.
        // await _authService.persistToken(response['data']['token']);

        // Panggil refreshUserProfile untuk mengambil data lengkap.
        await refreshUserProfile();

        _setLoading(false);
        return _user != null;
      } else {
        _clearAuth();
        _setLoading(false);
        return false;
      }
    } catch (e) {
      print('[UserProvider] Login Error: $e');
      _clearAuth();
      _setLoading(false);
      return false;
    }
  }

  /// Mencoba register pengguna baru dan langsung mengambil profil lengkap.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
  }) async {
    _setLoading(true);
    try {
      final response = await _authService.register(
          name: name,
          email: email,
          password: password,
          passwordConfirmation: passwordConfirmation,
          role: role);

      if (response['success'] == true) {
        // --- PERBAIKAN DI SINI ---
        // Baris ini dihapus karena _authService.register() sudah menyimpan token.
        // await _authService.persistToken(response['data']['token']);

        await refreshUserProfile();
        _setLoading(false);
        return _user != null;
      } else {
        _clearAuth();
        _setLoading(false);
        return false;
      }
    } catch (e) {
      print('[UserProvider] Register Error: $e');
      _clearAuth();
      _setLoading(false);
      return false;
    }
  }

  /// Melakukan logout.
  Future<void> logout() async {
    _setLoading(true);
    await _authService.logout();
    _clearAuth();
    _setLoading(false);
  }

  /// Me-refresh data profil dari server.
  /// Ini adalah fungsi kunci untuk auto-login dan update data.
  Future<void> refreshUserProfile() async {
    final storedToken = await _authService.getToken();
    if (storedToken == null) {
      _clearAuth();
      return;
    }

    _token = storedToken;

    try {
      final updatedUser = await _authService.getUserProfile();
      if (updatedUser != null) {
        _user = updatedUser;
      } else {
        _clearAuth();
      }
    } catch (e) {
      print('[UserProvider] Refresh Profile Error: $e');
      _clearAuth();
    }
    notifyListeners();
  }

  /// Memperbarui state profil lokal setelah form edit disimpan.
  void updateUserProfile(dynamic profile) {
    if (_user == null) return;

    if (profile is StudentModel) {
      _user = _user!.copyWith(studentProfile: profile);
    } else if (profile is LectureModel) {
      _user = _user!.copyWith(lectureProfile: profile);
    }

    notifyListeners();
  }

  // --- Helper Methods ---

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _clearAuth() {
    _user = null;
    _token = null;
    _authService.deleteToken();
    notifyListeners();
  }
}
