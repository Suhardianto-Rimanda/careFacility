import 'package:app_carefacility/auth/auth_wrapper.dart';
import 'package:app_carefacility/database/model/StudentModel.dart';
import 'package:app_carefacility/database/model/UserModel.dart';
import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:app_carefacility/database/database_helper.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import halaman form untuk membuat profil baru
import 'create_student_profile_page.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Pindahkan fungsi-fungsi ke dalam State class

  void _logout() {
    Provider.of<UserProvider>(context, listen: false).logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthWrapper()), (route) => false);
    }
  }

  void _showEditProfileSheet(BuildContext context, StudentModel studentProfile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        // Kita akan membuat _EditProfileForm di bawah
        child: _EditProfileForm(studentProfile: studentProfile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan 'watch' untuk mendengarkan perubahan pada UserProvider
    final user = context.watch<UserProvider>().user;

    // Tampilkan loading jika data user dasar sekalipun belum ada
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // --- LOGIKA UTAMA DI SINI ---
    // Cek apakah profil spesifik (studentProfile) sudah ada atau belum
    if (user.studentProfile == null) {
      // Jika TIDAK ADA, tampilkan ajakan untuk membuat profil
      return _buildCreateProfilePrompt(context, user);
    } else {
      // Jika ADA, tampilkan profil lengkap seperti biasa
      final studentProfile = user.studentProfile!;
      return Scaffold(
        appBar: AppBar(title: const Text('Profil Mahasiswa')),
        body: RefreshIndicator(
          onRefresh: () async => await context.read<UserProvider>().refreshUserProfile(),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildHeaderCard(context, user.nameUser, user.emailUser, user.roleUser),
              const SizedBox(height: 16),
              _buildProfileDetailsCard(context, studentProfile),
              const SizedBox(height: 24),
              _buildLogoutButton(context),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showEditProfileSheet(context, studentProfile),
          label: const Text('Edit Profil'),
          icon: const Icon(Icons.edit),
        ),
      );
    }
  }

  /// Widget yang ditampilkan jika profil belum ada.
  Widget _buildCreateProfilePrompt(BuildContext context, UserModel user) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lengkapi Profil')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.person_add_alt_1_outlined, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              Text('Halo, ${user.nameUser}!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'Anda belum melengkapi detail profil mahasiswa Anda. Silakan lengkapi profil untuk dapat menggunakan semua fitur.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  // Navigasi ke halaman form pembuatan profil
                  final bool? profileCreated = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateStudentProfilePage()),
                  );
                  // Jika profil berhasil dibuat (form pop dengan nilai true), refresh data
                  if (profileCreated == true && context.mounted) {
                    context.read<UserProvider>().refreshUserProfile();
                  }
                },
                icon: const Icon(Icons.edit_note),
                label: const Text('Lengkapi Profil Sekarang'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Implementasi UI untuk widget-widget helper
  Widget _buildHeaderCard(BuildContext context, String name, String email, String role) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: Theme.of(context).primaryColorLight,
              child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            Text(name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            Text(email, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Chip(label: Text(role), backgroundColor: Theme.of(context).primaryColor.withValues()),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetailsCard(BuildContext context, StudentModel student) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Detail Profil', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ),
          const Divider(),
          _buildProfileTile(context, icon: Icons.badge_outlined, title: 'NIM', subtitle: student.nimStudent),
          _buildProfileTile(context, icon: Icons.school_outlined, title: 'Jurusan', subtitle: student.majorStudent),
          _buildProfileTile(context, icon: Icons.calendar_today_outlined, title: 'Tahun Masuk', subtitle: student.entryYearStudent),
          _buildProfileTile(context, icon: Icons.phone_outlined, title: 'No. Telepon', subtitle: student.phoneStudent ?? 'Belum diisi'),
        ],
      ),
    );
  }

  Widget _buildProfileTile(BuildContext context, {required IconData icon, required String title, required String subtitle}) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title, style: const TextStyle(color: Colors.grey)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: Colors.black87)),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _logout(),
      icon: const Icon(Icons.logout, color: Colors.red),
      label: const Text('Logout', style: TextStyle(color: Colors.red)),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Colors.red),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

// Widget Form untuk mengedit profil (ditempatkan di sini untuk kelengkapan)
class _EditProfileForm extends StatefulWidget {
  final StudentModel studentProfile;
  const _EditProfileForm({required this.studentProfile});

  @override
  State<_EditProfileForm> createState() => __EditProfileFormState();
}

class __EditProfileFormState extends State<_EditProfileForm> {
  // ... (Implementasi _EditProfileForm tetap sama seperti sebelumnya)
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _nimController;
  late TextEditingController _majorController;
  late TextEditingController _entryYearController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.studentProfile.nameStudent);
    _nimController = TextEditingController(text: widget.studentProfile.nimStudent);
    _majorController = TextEditingController(text: widget.studentProfile.majorStudent);
    _entryYearController = TextEditingController(text: widget.studentProfile.entryYearStudent);
    _phoneController = TextEditingController(text: widget.studentProfile.phoneStudent);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _majorController.dispose();
    _entryYearController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitUpdate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _dbHelper.studentService.updateStudentProfile(
        studentId: widget.studentProfile.idStudent,
        name: _nameController.text,
        major: _majorController.text,
        entryYear: _entryYearController.text,
        phoneNumber: _phoneController.text,
      );

      if (mounted) {
        await Provider.of<UserProvider>(context, listen: false).refreshUserProfile();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: Colors.green));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: ${e.toString()}'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Edit Profil Mahasiswa', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _nimController, enabled: false, decoration: const InputDecoration(labelText: 'NIM (Tidak dapat diubah)', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextFormField(controller: _majorController, decoration: const InputDecoration(labelText: 'Jurusan', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _entryYearController, decoration: const InputDecoration(labelText: 'Tahun Masuk', border: OutlineInputBorder()), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'No. Telepon', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitUpdate,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white,)) : const Text('Simpan Perubahan'),
            )
          ],
        ),
      ),
    );
  }
}
