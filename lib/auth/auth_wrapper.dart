import 'package:app_carefacility/auth/login_page.dart';
import 'package:app_carefacility/screens/admin/home_screen.dart' as admin;
import 'package:app_carefacility/screens/shared/main_screen.dart';
import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Widget ini berfungsi sebagai "pintu gerbang" aplikasi.
/// Ia akan memutuskan halaman mana yang akan ditampilkan berdasarkan
/// status otentikasi pengguna.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Menggunakan FutureBuilder untuk menangani proses async
    return FutureBuilder(
      // --- PERBAIKAN DI SINI ---
      // Panggil fungsi refreshUserProfile, bukan tryAutoLogin
      future: Provider.of<UserProvider>(context, listen: false).refreshUserProfile(),
      builder: (ctx, authResultSnapshot) {
        // Selama proses pengecekan, tampilkan splash screen/loading
        if (authResultSnapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // Setelah selesai, gunakan Consumer untuk mendengarkan perubahan state
        return Consumer<UserProvider>(
          builder: (ctx, userProvider, _) {
            // Jika pengguna terotentikasi, arahkan ke halaman yang sesuai
            if (userProvider.isAuthenticated) {
              final userRole = userProvider.user?.roleUser;
              switch (userRole) {
                case 'Admin':
                  return const admin.HomeScreen();
                case 'Lecture':
                case 'Student':
                  return const MainScreen();
                default:
                // Jika peran tidak dikenali, fallback ke LoginPage
                  return const LoginPage();
              }
            }
            // Jika tidak, tampilkan LoginPage
            return const LoginPage();
          },
        );
      },
    );
  }
}

/// Widget sederhana untuk menampilkan layar loading
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shield_outlined,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            Text(
              'CareFacility',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
