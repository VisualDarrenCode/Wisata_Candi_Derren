import 'package:flutter/material.dart';

import '../services/local_auth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSaving = false;
  String _errorText = '';

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (name.isEmpty || username.isEmpty || password.isEmpty) {
      setState(() {
        _errorText = 'Nama, nama pengguna, dan kata sandi harus diisi';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = '';
    });

    final result = await const LocalAuthService().register(
      name: name,
      username: username,
      password: password,
    );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      if (result == RegistrationResult.alreadyRegistered) {
        _errorText = 'Akun lokal sudah terdaftar';
      } else if (result == RegistrationResult.storageFailure) {
        _errorText = 'Akun gagal disimpan. Silakan coba lagi.';
      }
    });
    if (result == RegistrationResult.registered) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                key: const ValueKey('signup-name'),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              TextField(
                key: const ValueKey('signup-username'),
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pengguna',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              TextField(
                key: const ValueKey('signup-password'),
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Kata Sandi',
                  errorText: _errorText.isNotEmpty ? _errorText : null,
                  border: const OutlineInputBorder(),
                ),
                obscureText: true,
                onSubmitted: (_) => _register(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _register,
                  child: Text(_isSaving ? 'Menyimpan...' : 'Daftar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
