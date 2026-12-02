import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sqflite/sqflite.dart';
import 'package:geolocator/geolocator.dart';

import 'login_page.dart';
import 'dashboard_page.dart';
import 'daftar_barang_page.dart';
import 'riwayat_page.dart';
import 'help_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final path = p.join(await getDatabasesPath(), 'inventaris_air_v2.db');

  final db = await openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('CREATE TABLE Users (id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT UNIQUE, password TEXT, nama_toko TEXT)');
      await db.execute('CREATE TABLE Barang (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, nama TEXT, kategori TEXT, stok INTEGER, image TEXT)');
      await db.execute('CREATE TABLE Riwayat (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, tipe TEXT, barang TEXT, jumlah TEXT, waktu TEXT, lokasi TEXT, isMasuk INTEGER)');
    },
  );

  runApp(MaterialApp(
    title: 'Inventaris Air Mineral',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0284C7),
        primary: const Color(0xFF0284C7),
        secondary: const Color(0xFF06B6D4),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF4F8FB),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF026AA7),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE0EEF8), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.8),
        ),
      ),
    ),
    home: LoginPage(db: db),
  ));
}

class MainNavigation extends StatefulWidget {
  final Database db;
  final int userId;
  final String namaToko;

  const MainNavigation({super.key, required this.db, required this.userId, required this.namaToko});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  List daftarBarang = [];
  List riwayatTransaksi = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final barang = await widget.db.query('Barang', where: 'user_id = ?', whereArgs: [widget.userId]);
    final riwayat = await widget.db.query('Riwayat', where: 'user_id = ?', whereArgs: [widget.userId], orderBy: 'id DESC');
    if (!mounted) return;
    setState(() {
      daftarBarang = barang;
      riwayatTransaksi = riwayat;
    });
  }

  Future<String> getLokasiSekarang() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return 'GPS Nonaktif';
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return 'Izin Lokasi Ditolak';

      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium));
      return 'Lat: ${pos.latitude.toStringAsFixed(4)}, Lng:${pos.longitude.toStringAsFixed(4)}';
    } catch (_) {
      return 'Lokasi Gudang Utama';
    }
  }

  Future<void> simpanBarang(BuildContext context, {int? id}) async {
    final dataLama = id == null ? null : daftarBarang.firstWhere((item) => item['id'] == id);
    final namaCtrl = TextEditingController(text: dataLama?['nama']?.toString() ?? '');
    final kategoriCtrl = TextEditingController(text: dataLama?['kategori']?.toString() ?? '');
    final stokCtrl = TextEditingController(text: dataLama?['stok']?.toString() ?? '');
    final rawImage = dataLama?['image']?.toString() ?? '';
    // Pastikan hanya membaca path file lokal, abaikan jika masih sisa URL lama
    String imagePath = rawImage.startsWith('http') ? '' : rawImage;
    final picker = ImagePicker();

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> pilihFoto(ImageSource source) async {
            try {
              final picked = await picker.pickImage(source: source, imageQuality: 80);
              if (picked == null) return;

              // Salin file gambar ke direktori permanen aplikasi
              final appDir = await getApplicationDocumentsDirectory();
              final fileName = 'produk_${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
              final savedFile = await File(picked.path).copy('${appDir.path}/$fileName');

              setDialogState(() {
                imagePath = savedFile.path;
              });
            } catch (_) {}
          }

          Widget buildPreviewFoto() {
            if (imagePath.isEmpty || !File(imagePath).existsSync()) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE0F2FE),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add_a_photo_rounded, color: Color(0xFF0284C7), size: 26),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ambil foto atau pilih dari galeri',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              );
            }

            return Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(imagePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.water_drop_rounded, color: Color(0xFF0284C7), size: 40),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: InkWell(
                    onTap: () => setDialogState(() => imagePath = ''),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            );
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    id == null ? Icons.add_circle_outline : Icons.edit_note,
                    color: const Color(0xFF0284C7),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  id == null ? 'Tambah Produk Air' : 'Edit Produk Air',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 4),
                  // Kotak Pratinjau Foto Lokal
                  Container(
                    height: 130,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: buildPreviewFoto(),
                  ),
                  const SizedBox(height: 10),
                  // Tombol Galeri & Kamera
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pilihFoto(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_rounded, size: 18),
                          label: const Text('Galeri', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0284C7),
                            side: const BorderSide(color: Color(0xFF0284C7)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pilihFoto(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded, size: 18),
                          label: const Text('Kamera', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0D9488),
                            side: const BorderSide(color: Color(0xFF0D9488)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: namaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Barang',
                      prefixIcon: Icon(Icons.water_drop_outlined, color: Color(0xFF0284C7)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: kategoriCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Kategori (Galon/Botol/Gelas)',
                      prefixIcon: Icon(Icons.category_outlined, color: Color(0xFF0284C7)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: stokCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Stok',
                      prefixIcon: Icon(Icons.inventory_2_outlined, color: Color(0xFF0284C7)),
                    ),
                  ),
                ],
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFF64748B)),
                child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final nama = namaCtrl.text.trim();
                  final kategori = kategoriCtrl.text.trim();
                  final stok = int.tryParse(stokCtrl.text.trim());
                  if (nama.isEmpty || kategori.isEmpty || stok == null) return;

                  final data = {
                    'user_id': widget.userId,
                    'nama': nama,
                    'kategori': kategori,
                    'stok': stok,
                    'image': imagePath.trim(), // Menyimpan path file HP (atau kosong jika tidak pilih foto)
                  };

                  if (id == null) {
                    await widget.db.insert('Barang', data);
                  } else {
                    await widget.db.update('Barang', data, where: 'id = ? AND user_id = ?', whereArgs: [id, widget.userId]);
                  }

                  if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                  await loadData();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> hapusBarang(int id) async {
    await widget.db.delete('Barang', where: 'id = ? AND user_id = ?', whereArgs: [id, widget.userId]);
    await loadData();
  }

  Future<void> updateStokDanRiwayat(Map barang, int stokBaru) async {
    final selisih = stokBaru - (barang['stok'] as int);
    if (selisih == 0) return;

    final lokasi = await getLokasiSekarang();
    final now = DateTime.now();
    final waktu = '${now.day}/${now.month}/${now.year}, ${now.hour}:${now.minute.toString().padLeft(2, '0')}';

    await widget.db.update('Barang', {'stok': stokBaru}, where: 'id = ? AND user_id = ?', whereArgs: [barang['id'], widget.userId]);
    await widget.db.insert('Riwayat', {
      'user_id': widget.userId,
      'tipe': selisih > 0 ? 'Barang Masuk' : 'Barang Keluar',
      'barang': barang['nama'],
      'jumlah': selisih > 0 ? '+$selisih' : '$selisih',
      'waktu': waktu,
      'lokasi': lokasi,
      'isMasuk': selisih > 0 ? 1 : 0,
    });
    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        daftarBarang: daftarBarang,
        riwayat: riwayatTransaksi,
        namaToko: widget.namaToko,
        onLogout: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(db: widget.db))),
      ),
      DaftarBarangPage(
        daftarBarang: daftarBarang,
        onUpdateStok: updateStokDanRiwayat,
        onSimpanBarang: simpanBarang,
        onHapusBarang: hapusBarang,
      ),
      RiwayatPage(riwayat: riwayatTransaksi),
      const HelpPage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0284C7).withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE0F2FE),
          elevation: 0,
          height: 68,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: Color(0xFF64748B)),
              selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFF0284C7)),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.water_drop_outlined, color: Color(0xFF64748B)),
              selectedIcon: Icon(Icons.water_drop_rounded, color: Color(0xFF0284C7)),
              label: 'Barang',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_rounded, color: Color(0xFF64748B)),
              selectedIcon: Icon(Icons.history_rounded, color: Color(0xFF0284C7)),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.help_outline_rounded, color: Color(0xFF64748B)),
              selectedIcon: Icon(Icons.help_rounded, color: Color(0xFF0284C7)),
              label: 'Help',
            ),
          ],
        ),
      ),
    );
  }
}