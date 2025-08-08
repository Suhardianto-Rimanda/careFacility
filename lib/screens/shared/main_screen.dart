import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import UserProvider untuk mendapatkan data pengguna yang sedang login
import 'package:app_carefacility/services/provider/user_provider.dart';

// Menggunakan alias 'student' dan 'lecture' untuk membedakan semua layar spesifik peran
import 'package:app_carefacility/screens/student/home_screen.dart' as student_home;
import 'package:app_carefacility/screens/lecture/home_screen.dart' as lecture_home;
import 'package:app_carefacility/screens/student/profile_screen.dart' as student_profile;
import 'package:app_carefacility/screens/lecture/profile_screen.dart' as lecture_profile;
import 'package:app_carefacility/screens/student/report_screen.dart' as student_report;
import 'package:app_carefacility/screens/lecture/report_screen.dart' as lecture_report;


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Mendapatkan data pengguna dari UserProvider
    final user = context.watch<UserProvider>().user;

    // Menentukan widget yang akan ditampilkan berdasarkan peran
    Widget homePageWidget;
    Widget reportPageWidget; // <-- Variabel baru untuk ReportScreen
    Widget profilePageWidget;

    switch (user?.roleUser) {
      case 'Student':
        homePageWidget = const student_home.HomeScreen();
        reportPageWidget = const student_report.ReportScreen(); // <-- Layar laporan untuk Student
        profilePageWidget = const student_profile.ProfileScreen();
        break;
      case 'Lecture':
        homePageWidget = const lecture_home.HomeScreen();
        reportPageWidget = const lecture_report.ReportScreen(); // <-- Layar laporan untuk Lecture
        profilePageWidget = const lecture_profile.ProfileScreen();
        break;
      default:
      // Fallback jika peran tidak dikenali atau user masih loading
        homePageWidget = _buildLoadingScreen();
        reportPageWidget = _buildLoadingScreen(); // <-- Fallback untuk ReportScreen
        profilePageWidget = _buildLoadingScreen();
        break;
    }

    // Daftar halaman sekarang sepenuhnya dinamis untuk semua tab
    final List<Widget> pages = <Widget>[
      homePageWidget,
      reportPageWidget, // <-- Menggunakan widget dinamis
      profilePageWidget,
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: 'Laporan Saya',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey[600],
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  // Widget helper untuk menampilkan state loading
  Widget _buildLoadingScreen() {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 10),
            Text('Memuat data pengguna...'),
          ],
        ),
      ),
    );
  }
}
