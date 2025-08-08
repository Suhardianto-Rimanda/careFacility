import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/database/model/UserModel.dart';
import 'package:flutter/material.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<UserModel>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _dbHelper.userService.getAllUsers();
  }

  Future<void> _refreshUsers() async {
    setState(() {
      _usersFuture = _dbHelper.userService.getAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manajemen Pengguna'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.school_outlined), text: 'Dosen'),
              Tab(icon: Icon(Icons.person_outline), text: 'Mahasiswa'),
            ],
          ),
        ),
        body: FutureBuilder<List<UserModel>>(
          future: _usersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Tidak ada data pengguna.'));
            }

            final users = snapshot.data!;
            final lecturers = users.where((user) => user.roleUser == 'Lecture').toList();
            final students = users.where((user) => user.roleUser == 'Student').toList();

            return TabBarView(
              children: [
                _buildUserList(lecturers, 'Dosen', _refreshUsers),
                _buildUserList(students, 'Mahasiswa', _refreshUsers),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildUserList(List<UserModel> users, String role, Future<void> Function() onRefresh) {
    if (users.isEmpty) {
      return Center(child: Text('Tidak ada pengguna dengan peran $role.'));
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).primaryColorLight,
                child: Text(user.nameUser[0].toUpperCase(), style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
              ),
              title: Text(user.nameUser, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(user.emailUser),
            ),
          );
        },
      ),
    );
  }
}
