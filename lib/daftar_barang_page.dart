import 'dart:io';
import 'package:flutter/material.dart';
import 'detail_barang_page.dart';

class DaftarBarangPage extends StatefulWidget {
  final List daftarBarang;
  final Future<void> Function(Map barang, int stokBaru) onUpdateStok;
  final Future<void> Function(BuildContext context, {int? id}) onSimpanBarang;
  final Future<void> Function(int id) onHapusBarang;

  const DaftarBarangPage({
    super.key,
    required this.daftarBarang,
    required this.onUpdateStok,
    required this.onSimpanBarang,
    required this.onHapusBarang,
  });

  @override
  State<DaftarBarangPage> createState() => _DaftarBarangPageState();
}

class _DaftarBarangPageState extends State<DaftarBarangPage> {
  final searchController = TextEditingController();
  String kataKunci = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Widget _buildProductThumbnail(String imagePath) {
    final fallback = Container(
      width: 64,
      height: 64,
      color: const Color(0xFFE0F2FE),
      child: const Icon(Icons.water_drop_rounded, color: Color(0xFF0284C7), size: 30),
    );

    if (imagePath.isEmpty || imagePath.startsWith('http') || !File(imagePath).existsSync()) {
      return fallback;
    }

    return Image.file(
      File(imagePath),
      width: 64,
      height: 64,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter barang berdasarkan nama atau kategori secara real-time
    final hasilFilter = widget.daftarBarang.where((item) {
      final nama = item['nama'].toString().toLowerCase();
      final kategori = item['kategori'].toString().toLowerCase();
      final query = kataKunci.toLowerCase();
      return nama.contains(query) || kategori.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF014F86), Color(0xFF0284C7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Daftar Produk Air',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0284C7),
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: () => widget.onSimpanBarang(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Produk', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Kolom Pencarian (Search Bar)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE0EEF8))),
            ),
            child: TextField(
              controller: searchController,
              onChanged: (value) => setState(() => kataKunci = value),
              decoration: InputDecoration(
                hintText: 'Cari nama produk atau kategori...',
                hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0284C7)),
                suffixIcon: kataKunci.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                  onPressed: () {
                    searchController.clear();
                    setState(() => kataKunci = '');
                  },
                )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF4F8FB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE0EEF8)),
                ),
              ),
            ),
          ),

          // Daftar Hasil Pencarian
          Expanded(
            child: hasilFilter.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE0F2FE),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.water_drop_outlined, size: 48, color: Color(0xFF0284C7)),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.daftarBarang.isEmpty
                          ? 'Belum ada data barang.\nTekan tombol "+ Tambah Produk" untuk memulai.'
                          : 'Produk "$kataKunci" tidak ditemukan.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
              itemCount: hasilFilter.length,
              itemBuilder: (context, index) {
                final barang = hasilFilter[index];
                final int stok = barang['stok'] as int;
                final bool isMenipis = stok < 20;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isMenipis ? const Color(0xFFFECDD3) : const Color(0xFFE0EEF8),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0284C7).withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      final stokBaru = await Navigator.push<int>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailBarangPage(
                            nama: barang['nama'].toString(),
                            kategori: barang['kategori'].toString(),
                            stok: stok,
                            imageUrl: barang['image']?.toString() ?? '',
                          ),
                        ),
                      );

                      if (stokBaru != null && stokBaru != stok) {
                        await widget.onUpdateStok(barang, stokBaru);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: _buildProductThumbnail(barang['image']?.toString() ?? ''),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  barang['nama'].toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0F2FE),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        barang['kategori'].toString(),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF0284C7),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isMenipis ? const Color(0xFFFFE4E6) : const Color(0xFFCCFBF1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Stok: $stok',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isMenipis ? const Color(0xFFE11D48) : const Color(0xFF0D9488),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => widget.onSimpanBarang(context, id: barang['id'] as int),
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F2FE),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.edit_rounded, color: Color(0xFF0284C7), size: 18),
                                ),
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => widget.onHapusBarang(barang['id'] as int),
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFE4E6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE11D48), size: 18),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}