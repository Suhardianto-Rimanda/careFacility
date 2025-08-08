import 'package:app_carefacility/auth/auth_wrapper.dart';
import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/database/model/LectureModel.dart';
import 'package:app_carefacility/database/model/UserModel.dart';
import 'package:app_carefacility/services/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import halaman form baru untuk membuat profil dosen
import 'create_lecture_profile_page.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Gunakan post-frame callback untuk memastikan context tersedia saat dipanggil
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndLoadProfile();
    });
  }

  /// Memeriksa apakah profil dosen sudah ada, jika tidak, panggil API untuk refresh.
  void _checkAndLoadProfile() {
    // Gunakan .read karena ini adalah aksi sekali jalan di dalam callback
    final userProvider = context.read<UserProvider>();
    if (userProvider.user != null && userProvider.user!.lectureProfile == null) {
      userProvider.refreshUserProfile();
    }
  }

  void _logout() {
    Provider.of<UserProvider>(context, listen: false).logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthWrapper()), (route) => false);
    }
  }

  void _showEditProfileSheet(BuildContext context, LectureModel lectureProfile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: _EditProfileForm(lectureProfile: lectureProfile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan .watch untuk mendengarkan perubahan pada UserProvider
    final user = context.watch<UserProvider>().user;

    // Tampilkan loading jika data user dasar sekalipun belum ada
    if (user == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Profil')),
          body: const Center(child: CircularProgressIndicator()));
    }

    // Cek apakah profil dosen sudah ada
    if (user.lectureProfile == null) {
      // Jika TIDAK ADA, tampilkan ajakan untuk membuat profil
      return _buildCreateProfilePrompt(context, user);
    } else {
      // Jika ADA, tampilkan profil lengkap
      final lectureProfile = user.lectureProfile!;
      return Scaffold(
        appBar: AppBar(title: const Text('Profil Dosen')),
        body: RefreshIndicator(
          onRefresh: () async =>
          await context.read<UserProvider>().refreshUserProfile(),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildHeaderCard(context, user.nameUser, user.emailUser, user.roleUser),
              const SizedBox(height: 16),
              _buildProfileDetailsCard(context, lectureProfile),
              const SizedBox(height: 24),
              _buildLogoutButton(context),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showEditProfileSheet(context, lectureProfile),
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
              Text('Halo, ${user.nameUser}!',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'Anda belum melengkapi detail profil dosen Anda. Silakan lengkapi profil untuk dapat menggunakan semua fitur.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  // Navigasi ke halaman form pembuatan profil
                  final bool? profileCreated = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CreateLectureProfilePage()),
                  );
                  // Jika profil berhasil dibuat, refresh data
                  if (profileCreated == true && context.mounted) {
                    context.read<UserProvider>().refreshUserProfile();
                  }
                },
                icon: const Icon(Icons.edit_note),
                label: const Text('Lengkapi Profil Sekarang'),
                style: ElevatedButton.styleFrom(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Implementasi UI untuk Widget-widget Helper ---

  Widget _buildHeaderCard(
      BuildContext context, String name, String email, String role) {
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
              child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            Text(name,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            Text(email,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Chip(
                label: Text(role),
                backgroundColor: Theme.of(context).primaryColor.withValues()),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetailsCard(BuildContext context, LectureModel lecture) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Detail Profil',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          const Divider(),
          _buildProfileTile(context,
              icon: Icons.badge_outlined,
              title: 'NIDN',
              subtitle: lecture.nidnLecture),
          _buildProfileTile(context,
              icon: Icons.business_outlined,
              title: 'Departemen',
              subtitle: lecture.departmentLecture),
          _buildProfileTile(context,
              icon: Icons.phone_outlined,
              title: 'No. Telepon',
              subtitle: lecture.phoneLecture ?? 'Belum diisi'),
        ],
      ),
    );
  }

  Widget _buildProfileTile(BuildContext context,
      {required IconData icon,
        required String title,
        required String subtitle}) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title, style: const TextStyle(color: Colors.grey)),
      subtitle: Text(subtitle,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600, color: Colors.black87)),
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

/// Form untuk mengedit profil dosen
class _EditProfileForm extends StatefulWidget {
  final LectureModel lectureProfile;
  const _EditProfileForm({required this.lectureProfile});

  @override
  State<_EditProfileForm> createState() => __EditProfileFormState();
}

class __EditProfileFormState extends State<_EditProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _nidnController;
  late TextEditingController _departmentController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.lectureProfile.nameLecture);
    _nidnController = TextEditingController(text: widget.lectureProfile.nidnLecture);
    _departmentController = TextEditingController(text: widget.lectureProfile.departmentLecture);
    _phoneController = TextEditingController(text: widget.lectureProfile.phoneLecture);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nidnController.dispose();
    _departmentController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitUpdate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _dbHelper.lectureService.updateLectureProfile(
        lectureId: widget.lectureProfile.idLecture,
        name: _nameController.text,
        nidn: _nidnController.text,
        department: _departmentController.text,
        phoneNumber: _phoneController.text,
      );

      if (mounted) {
        // Panggil fungsi untuk refresh data user di UserProvider
        await Provider.of<UserProvider>(context, listen: false)
            .refreshUserProfile();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Profil berhasil diperbarui!'),
            backgroundColor: Colors.green));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal: ${e.toString()}'), backgroundColor: Colors.red));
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
            Text('Edit Profil Dosen',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: 'Nama Lengkap', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: _nidnController,
                enabled: false,
                decoration: const InputDecoration(
                    labelText: 'NIDN (Tidak dapat diubah)',
                    border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextFormField(
                controller: _departmentController,
                decoration: const InputDecoration(
                    labelText: 'Departemen', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                    labelText: 'No. Telepon', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitUpdate,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ))
                  : const Text('Simpan Perubahan'),
            )
          ],
        ),
      ),
    );
  }
}
