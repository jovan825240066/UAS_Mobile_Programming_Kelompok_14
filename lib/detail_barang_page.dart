import 'dart:io';
import 'package:flutter/material.dart';

class DetailBarangPage extends StatefulWidget {
  final String nama;
  final String kategori;
  final int stok;
  final String imageUrl;

  const DetailBarangPage({
    super.key,
    required this.nama,
    required this.kategori,
    required this.stok,
    required this.imageUrl,
  });

  @override
  State<DetailBarangPage> createState() => _DetailBarangPageState();
}

class _DetailBarangPageState extends State<DetailBarangPage> {
  String? modeTransaksi; // null, 'keluar', atau 'masuk'
  final jumlahController = TextEditingController(text: '1');

  @override
  void dispose() {
    jumlahController.dispose();
    super.dispose();
  }

  int? get _stokAkhir {
    if (modeTransaksi == null) return widget.stok;
    final jumlah = int.tryParse(jumlahController.text.trim());
    if (jumlah == null || jumlah <= 0) return null;
    return modeTransaksi == 'masuk' ? widget.stok + jumlah : widget.stok - jumlah;
  }

  void _simpanPerubahan() {
    final akhir = _stokAkhir;
    if (akhir == null || akhir < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: const Color(0xFFDC2626),
          content: Text(akhir == null ? 'Masukkan angka minimal 1!' : 'Stok tidak cukup! Sisa stok: ${widget.stok}.'),
        ),
      );
      return;
    }

    if (modeTransaksi != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: const Color(0xFF014F86),
          content: const Text('Menyimpan stok & merekam lokasi GPS...'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    Navigator.pop(context, akhir);
  }

  Widget _buildHeaderImage() {
    final fallback = Container(
      height: 230,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: const Center(
        child: Icon(Icons.water_drop_rounded, size: 84, color: Color(0xFF0284C7)),
      ),
    );

    if (widget.imageUrl.isEmpty || widget.imageUrl.startsWith('http') || !File(widget.imageUrl).existsSync()) {
      return fallback;
    }

    return Image.file(
      File(widget.imageUrl),
      width: double.infinity,
      height: 230,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  Widget _tombolMode(String mode, String label, IconData icon, Color warna, Color bgLembut) {
    final aktif = modeTransaksi == mode;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() {
          modeTransaksi = mode;
          jumlahController.text = '1';
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: aktif ? warna : bgLembut,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: aktif ? warna : warna.withValues(alpha: 0.35),
              width: aktif ? 2 : 1.2,
            ),
            boxShadow: aktif
                ? [
              BoxShadow(
                color: warna.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: aktif ? Colors.white : warna, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: aktif ? Colors.white : warna,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final akhir = _stokAkhir;
    final isMasuk = modeTransaksi == 'masuk';
    final warnaTema = isMasuk ? const Color(0xFF0D9488) : const Color(0xFFF97316);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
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
        title: const Text('Detail & Mutasi Stok', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _buildHeaderImage(),
                Positioned(
                  bottom: 12,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF014F86).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.category_rounded, color: Color(0xFF7DD3FC), size: 14),
                        const SizedBox(width: 6),
                        Text(
                          widget.kategori,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.nama,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE0EEF8)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0284C7).withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.inventory_2_rounded, color: Color(0xFF0284C7)),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Stok Tersedia',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                ),
                                Text(
                                  'Jumlah unit saat ini di gudang',
                                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          '${widget.stok}',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Pilih Jenis Transaksi',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _tombolMode('keluar', 'Barang Keluar', Icons.remove_circle_outline, const Color(0xFFF97316), const Color(0xFFFFF7ED)),
                      const SizedBox(width: 12),
                      _tombolMode('masuk', 'Barang Masuk', Icons.add_circle_outline, const Color(0xFF0D9488), const Color(0xFFF0FDFA)),
                    ],
                  ),
                  if (modeTransaksi != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: warnaTema, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: warnaTema.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMasuk ? 'Jumlah Barang Masuk (+)' : 'Jumlah Barang Keluar (-)',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: warnaTema),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: jumlahController,
                            keyboardType: TextInputType.number,
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) => _simpanPerubahan(),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              hintText: 'Default: 1',
                              prefixIcon: Icon(
                                isMasuk ? Icons.add_circle_outline : Icons.remove_circle_outline,
                                color: warnaTema,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (akhir == null || akhir < 0)
                                  ? const Color(0xFFFFE4E6)
                                  : warnaTema.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              akhir == null
                                  ? 'Masukkan angka minimal 1'
                                  : akhir < 0
                                  ? 'Stok tidak cukup! Maksimal keluar: ${widget.stok}'
                                  : 'Estimasi Stok Akhir: $akhir (${isMasuk ? "+" : "-"}${jumlahController.text})',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: (akhir == null || akhir < 0) ? const Color(0xFFE11D48) : warnaTema,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE0EEF8))),
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _simpanPerubahan,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}