import 'package:flutter/material.dart';

import '../services/local_auth_service.dart';
import '../widgets/profile_info_item.dart';
import 'sign_in_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = const LocalAuthService();
  late Future<UserCredentials?> _credentials;

  @override
  void initState() {
    super.initState();
    _credentials = _authService.readCredentials();
  }

  Future<void> _editFullName(String currentName) async {
    final updatedName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: currentName),
    );

    if (updatedName == null || !mounted) return;
    if (updatedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lengkap tidak boleh kosong')),
      );
      return;
    }

    final saved = await _authService.updateName(updatedName);
    if (!mounted) return;
    if (saved) {
      setState(() {
        _credentials = _authService.readCredentials();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama gagal disimpan. Silakan coba lagi.'),
        ),
      );
    }
  }

  void _signOut() {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: FutureBuilder<UserCredentials?>(
        future: _credentials,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat profil: ${snapshot.error}'),
            );
          }

          final credentials = snapshot.data;
          if (credentials == null) {
            return const Center(child: Text('Data akun tidak ditemukan.'));
          }

          return _buildProfile(credentials);
        },
      ),
    );
  }

  Widget _buildProfile(UserCredentials credentials) {
    return Stack(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          color: Colors.deepPurple,
        ),
        SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 150),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.deepPurple, width: 2),
                        shape: BoxShape.circle,
                      ),
                      child: const CircleAvatar(
                        radius: 50,
                        backgroundImage: AssetImage(
                          'images/placeholder_image.png',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      ProfileInfoItem(
                        icon: Icons.lock,
                        label: 'Pengguna',
                        value: credentials.username,
                        iconColor: Colors.amber,
                      ),
                      const SizedBox(height: 4),
                      Divider(color: Colors.deepPurple[100]),
                      const SizedBox(height: 4),
                      ProfileInfoItem(
                        icon: Icons.person,
                        label: 'Nama',
                        value: credentials.name,
                        showEditIcon: true,
                        onEditPressed: () => _editFullName(credentials.name),
                        iconColor: Colors.blue,
                      ),
                      const SizedBox(height: 4),
                      Divider(color: Colors.deepPurple[100]),
                      const SizedBox(height: 4),
                      const ProfileInfoItem(
                        icon: Icons.favorite,
                        label: 'Favorit',
                        value: '0',
                        iconColor: Colors.red,
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        key: const ValueKey('profile-sign-out'),
                        onPressed: _signOut,
                        child: const Text('Sign Out'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Nama Lengkap'),
      content: TextField(
        key: const ValueKey('profile-edit-name'),
        controller: _controller,
        decoration: const InputDecoration(labelText: 'Nama Lengkap'),
        textCapitalization: TextCapitalization.words,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
