import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:app_carefacility/auth/auth_wrapper.dart'; // Import AuthWrapper
import 'package:app_carefacility/services/provider/user_provider.dart';

Future<void> main() async {
  // Pastikan semua binding framework siap sebelum menjalankan kode async
  WidgetsFlutterBinding.ensureInitialized();
  // Muat environment variables dari file .env
  await dotenv.load(fileName: ".env");

  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Menggunakan MultiProvider jika di masa depan ada provider lain
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'CareFacility',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          scaffoldBackgroundColor: Colors.grey[100],
          appBarTheme: const AppBarTheme(
            foregroundColor: Colors.black87,
          ),
        ),
        debugShowCheckedModeBanner: false,
        // --- PERUBAHAN UTAMA DI SINI ---
        // Halaman awal aplikasi sekarang adalah AuthWrapper
        home: const AuthWrapper(),
      ),
    );
  }
}
