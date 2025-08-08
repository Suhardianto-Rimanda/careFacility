import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:app_carefacility/auth/register_page.dart';
import 'package:app_carefacility/screens/admin/home_screen.dart' as admin;
import 'package:app_carefacility/screens/shared/main_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Logika untuk proses login, sekarang memanggil provider.
  Future<void> _login() async {
    // Validasi form terlebih dahulu
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Dapatkan instance UserProvider tanpa listen, karena kita hanya memanggil fungsi
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Panggil fungsi login dari provider
    final bool isLoggedIn = await userProvider.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    // Lakukan pengecekan setelah proses login selesai
    if (mounted) {
      if (isLoggedIn) {
        // Jika berhasil, navigasi berdasarkan peran user dari provider
        final userRole = userProvider.user?.roleUser;
        switch (userRole) {
          case 'Admin':
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const admin.HomeScreen()));
            break;
          case 'Lecture':
          case 'Student':
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainScreen()));
            break;
          default:
            _showError('Peran pengguna tidak dikenali.');
        }
      } else {
        // Jika gagal, tampilkan pesan error
        _showError('Login Gagal. Periksa kembali email dan password Anda.');
      }
    }
  }

  /// Helper untuk menampilkan SnackBar error.
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kita 'watch' provider di sini agar UI bisa rebuild saat isLoading berubah
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- Bagian Header/Logo ---
                Icon(
                  Icons.shield_outlined,
                  size: 80,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'Selamat Datang di CareFacility',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Laporkan masalah fasilitas dengan mudah',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 48),

                // --- Form Login ---
                Form(
                  key: _formKey,
                  child: Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(),
                          spreadRadius: 5,
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // --- Input Email ---
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return 'Email tidak boleh kosong';
                            if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) return 'Masukkan email yang valid';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // --- Input Password ---
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Password tidak boleh kosong' : null,
                        ),
                        const SizedBox(height: 24),

                        // --- Tombol Login ---
                        ElevatedButton(
                          onPressed: userProvider.isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: userProvider.isLoading
                              ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                              : const Text('LOGIN', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // --- Link ke Halaman Register ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Belum punya akun?'),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const RegisterPage()),
                      ),
                      child: const Text('Daftar di sini'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
