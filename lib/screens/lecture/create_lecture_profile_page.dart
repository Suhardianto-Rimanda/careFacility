import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CreateLectureProfilePage extends StatefulWidget {
  const CreateLectureProfilePage({super.key});

  @override
  State<CreateLectureProfilePage> createState() => _CreateLectureProfilePageState();
}

class _CreateLectureProfilePageState extends State<CreateLectureProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  // --- TAMBAHKAN CONTROLLER BARU UNTUK NAMA ---
  late TextEditingController _nameController;
  final _nidnController = TextEditingController();
  final _departmentController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller nama dengan data dari UserProvider
    final initialName = context.read<UserProvider>().user?.nameUser ?? '';
    _nameController = TextEditingController(text: initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nidnController.dispose();
    _departmentController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      // --- PERBAIKAN DI SINI ---
      // Gunakan nilai dari _nameController, bukan dari UserProvider lagi
      final response = await _dbHelper.lectureService.createLectureProfile(
        name: _nameController.text,
        nidn: _nidnController.text,
        department: _departmentController.text,
        phoneNumber: _phoneController.text,
      );

      if (mounted) {
        if (response['message'] == 'Profil berhasil dibuat') {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Profil berhasil dibuat!'),
            backgroundColor: Colors.green,
          ));
          Navigator.of(context).pop(true);
        } else {
          String errorMessage = "Terjadi kesalahan yang tidak diketahui.";

          if (response.containsKey('NIDN')) {
            errorMessage = 'NIDN: ${response['NIDN'][0]}';
          } else if (response.containsKey('department')) {
            errorMessage = 'Departemen: ${response['department'][0]}';
          } else if (response.containsKey('name_lecture')) {
            errorMessage = 'Nama: ${response['name_lecture'][0]}';
          } else if (response.containsKey('message')) {
            errorMessage = response['message'];
          }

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
      appBar: AppBar(title: const Text('Lengkapi Profil Dosen')),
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

              // --- TAMBAHKAN TEXTFORMFIELD UNTUK NAMA DI SINI ---
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap (dengan gelar)', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nidnController,
                decoration: const InputDecoration(labelText: 'NIDN', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'NIDN tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _departmentController,
                decoration: const InputDecoration(labelText: 'Departemen', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Departemen tidak boleh kosong' : null,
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
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white))
                    : const Text('Simpan Profil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
