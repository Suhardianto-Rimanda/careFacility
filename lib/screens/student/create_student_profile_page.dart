import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CreateStudentProfilePage extends StatefulWidget {
  const CreateStudentProfilePage({super.key});

  @override
  State<CreateStudentProfilePage> createState() => _CreateStudentProfilePageState();
}

class _CreateStudentProfilePageState extends State<CreateStudentProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  // Controller untuk setiap input form
  final _nimController = TextEditingController();
  final _majorController = TextEditingController();
  final _entryYearController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nimController.dispose();
    _majorController.dispose();
    _entryYearController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // Ambil nama dari UserProvider karena tidak ada di form
    final userName = context.read<UserProvider>().user?.nameUser ?? 'Nama tidak ditemukan';

    try {
      final response = await _dbHelper.studentService.createStudentProfile(
        name: userName,
        nim: _nimController.text,
        major: _majorController.text,
        entryYear: _entryYearController.text,
        phoneNumber: _phoneController.text,
      );

      if (mounted) {
        if (response['message'] == 'Profil berhasil dibuat') {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Profil berhasil dibuat!'),
            backgroundColor: Colors.green,
          ));
          // Kembali ke halaman sebelumnya dan kirim sinyal sukses (true)
          Navigator.of(context).pop(true);
        } else {
          // Menampilkan pesan error dari server jika ada
          final errorMessage = response['message'] ?? 'Terjadi kesalahan yang tidak diketahui.';
          _showError(errorMessage);
        }
      }
    } catch (e) {
      _showError('Gagal terhubung ke server: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lengkapi Profil Mahasiswa')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Silakan isi detail profil Anda untuk melanjutkan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nimController,
                decoration: const InputDecoration(labelText: 'NIM (Nomor Induk Mahasiswa)', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'NIM tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _majorController,
                decoration: const InputDecoration(labelText: 'Jurusan', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Jurusan tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _entryYearController,
                decoration: const InputDecoration(labelText: 'Tahun Masuk', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Tahun Masuk tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'No. Telepon (Opsional)', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitProfile,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(color: Colors.white),
                )
                    : const Text('Simpan Profil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
