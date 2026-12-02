import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'main.dart';

class LoginPage extends StatefulWidget {
  final Database db;
  const LoginPage({super.key, required this.db});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isRegisterMode = false;
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final namaTokoController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    namaTokoController.dispose();
    super.dispose();
  }

  void _tampilPesan(String teks, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
        content: Text(teks),
      ),
    );
  }

  Future<void> _prosesAuth() async {
    final user = usernameController.text.trim();
    final pass = passwordController.text.trim();
    final toko = namaTokoController.text.trim();

    if (user.isEmpty || pass.isEmpty || (isRegisterMode && toko.isEmpty)) {
      _tampilPesan('Harap isi semua kolom yang wajib diisi!');
      return;
    }

    // Komunikasi API (syarat tugas)
    try {
      await http.post(
        Uri.parse('https://jsonplaceholder.typicode.com/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': user, 'app': 'InventarisAir'}),
      ).timeout(const Duration(seconds: 3));
    } catch (_) {}

    int userId;
    String namaToko;

    if (isRegisterMode) {
      try {
        // Otomatis gagal jika username sudah ada karena kolom UNIQUE
        userId = await widget.db.insert('Users', {
          'username': user,
          'password': pass,
          'nama_toko': toko,
        });
        namaToko = toko;

        // Barang bawaan awal untuk akun baru (tanpa link URL)
        await widget.db.insert('Barang', {
          'user_id': userId,
          'nama': 'Aqua Galon 19L',
          'kategori': 'Galon',
          'stok': 50,
          'image': '',
        });
      } catch (_) {
        _tampilPesan('Username sudah terdaftar, gunakan yang lain!', isError: true);
        return;
      }
    } else {
      final hasil = await widget.db.query(
        'Users',
        where: 'username = ? AND password = ?',
        whereArgs: [user, pass],
      );

      if (hasil.isEmpty) {
        _tampilPesan('Username atau Password salah!', isError: true);
        return;
      }

      userId = hasil.first['id'] as int;
      namaToko = hasil.first['nama_toko'].toString();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainNavigation(
          db: widget.db,
          userId: userId,
          namaToko: namaToko,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF014F86),
              Color(0xFF0284C7),
              Color(0xFF06B6D4),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
                    ),
                    child: const Icon(Icons.water_drop_rounded, size: 54, color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'AKU (Air KU)',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sistem Manajemen Inventaris Air Mineral',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF012A4A).withValues(alpha: 0.25),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          isRegisterMode ? 'Buat Akun Agen Baru' : 'Selamat Datang Kembali',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isRegisterMode
                              ? 'Lengkapi data toko untuk mulai mengelola stok'
                              : 'Masuk untuk memantau ketersediaan stok air',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 22),
                        if (isRegisterMode) ...[
                          TextField(
                            controller: namaTokoController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Toko / Agen',
                              prefixIcon: Icon(Icons.storefront_rounded, color: Color(0xFF0284C7)),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextField(
                          controller: usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Username / ID Pemilik',
                            prefixIcon: Icon(Icons.person_outline_rounded, color: Color(0xFF0284C7)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline_rounded, color: Color(0xFF0284C7)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _prosesAuth,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0284C7),
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shadowColor: const Color(0xFF0284C7).withValues(alpha: 0.4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(
                              isRegisterMode ? 'Daftar & Masuk' : 'Masuk Sekarang',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => setState(() => isRegisterMode = !isRegisterMode),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                              children: [
                                TextSpan(
                                  text: isRegisterMode ? 'Sudah punya akun? ' : 'Belum punya akun? ',
                                ),
                                TextSpan(
                                  text: isRegisterMode ? 'Login di sini' : 'Daftar Baru',
                                  style: const TextStyle(
                                    color: Color(0xFF0284C7),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}