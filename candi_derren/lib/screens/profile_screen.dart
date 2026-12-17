import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../provider/favorite_provider.dart';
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

  String _imageFile = '';
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _credentials = _authService.readCredentials();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString('profile_image_path') ?? '';
    if (!mounted || savedPath.isEmpty) return;
    if (kIsWeb || File(savedPath).existsSync()) {
      setState(() {
        _imageFile = savedPath;
      });
    }
  }

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);
      if (!mounted) return;
      setState(() {
        _imageFile = pickedFile.path;
      });
    }
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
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
    final favCount = context.watch<FavoriteProvider>().count;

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
          return _buildProfile(
            username: credentials?.username ?? 'guest',
            name: credentials?.name ?? 'Pengguna Tamu',
            favoriteCount: favCount,
            isSignedIn: credentials != null,
          );
        },
      ),
    );
  }

  Widget _buildProfile({
    required String username,
    required String name,
    required int favoriteCount,
    required bool isSignedIn,
  }) {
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
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundImage: _imageFile.isNotEmpty
                                ? (kIsWeb
                                      ? NetworkImage(_imageFile)
                                      : FileImage(File(_imageFile)))
                                    as ImageProvider
                                : const AssetImage(
                                    'images/placeholder_image.png',
                                  ),
                          ),
                        ),
                        IconButton(
                          onPressed: _showPicker,
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.deepPurple,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.deepPurple[50],
                          ),
                        ),
                      ],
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
                        value: username,
                        iconColor: Colors.amber,
                      ),
                      const SizedBox(height: 4),
                      Divider(color: Colors.deepPurple[100]),
                      const SizedBox(height: 4),
                      ProfileInfoItem(
                        icon: Icons.person,
                        label: 'Nama',
                        value: name,
                        showEditIcon: true,
                        onEditPressed: () => _editFullName(name),
                        iconColor: Colors.blue,
                      ),
                      const SizedBox(height: 4),
                      Divider(color: Colors.deepPurple[100]),
                      const SizedBox(height: 4),
                      ProfileInfoItem(
                        icon: Icons.favorite,
                        label: 'Favorit',
                        value: favoriteCount.toString(),
                        iconColor: Colors.red,
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        key: const ValueKey('profile-sign-out'),
                        onPressed: _signOut,
                        child: Text(isSignedIn ? 'Sign Out' : 'Sign In'),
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