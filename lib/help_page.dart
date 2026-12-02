import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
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
          'Bantuan & Panduan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0284C7), Color(0xFF06B6D4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Tentang Aplikasi Inventaris Air Mineral',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Aplikasi ini membantu agen dan toko air mineral dalam memantau ketersediaan stok secara permanen menggunakan database lokal (SQLite), mencatat barang masuk/keluar, serta merekam lokasi GPS setiap transaksi.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFFF0F9FF)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Panduan Penggunaan (Manual Book)',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 12),
          _buildGuideTile(
            icon: Icons.dashboard_rounded,
            title: '1. Memantau Ringkasan di Dashboard',
            content:
            'Buka tab Dashboard untuk melihat Total Produk, Total Keseluruhan Stok, jumlah barang dengan Stok Menipis (< 20 unit), serta 3 aktivitas transaksi terakhir.',
          ),
          _buildGuideTile(
            icon: Icons.add_box_rounded,
            title: '2. Menambah, Mengedit & Menghapus Produk',
            content:
            'Buka tab Barang, lalu tekan tombol (+ Tambah Produk) di pojok kanan bawah untuk menambah produk air mineral baru beserta foto dari galeri atau kamera. Gunakan ikon pensil biru untuk mengubah data produk, atau ikon tempat sampah merah untuk menghapus produk.',
          ),
          _buildGuideTile(
            icon: Icons.sync_alt_rounded,
            title: '3. Mencatat Barang Masuk & Keluar',
            content:
            'Ketuk kartu produk pada tab Barang untuk masuk ke Detail Barang. Tekan tombol "Barang Masuk" (+) atau "Barang Keluar" (-), isi jumlahnya, lalu tekan "Simpan Perubahan" untuk memperbarui stok.',
          ),
          _buildGuideTile(
            icon: Icons.location_on_rounded,
            title: '4. Pengenalan Lokasi Otomatis (GPS)',
            content:
            'Setiap kali perubahan stok disimpan, aplikasi akan mendeteksi lokasi gudang atau toko Anda secara otomatis melalui GPS dan menyimpannya pada catatan riwayat.',
          ),
          _buildGuideTile(
            icon: Icons.history_rounded,
            title: '5. Melihat Riwayat Transaksi',
            content:
            'Buka tab Riwayat untuk memeriksa seluruh catatan keluar-masuk barang lengkap dengan status, selisih jumlah, waktu transaksi, dan lokasi pencatatan.',
          ),
          _buildGuideTile(
            icon: Icons.file_download_outlined,
            title: '6. Export Laporan ke Excel / Spreadsheet',
            content:
            'Buka tab Dashboard, lalu ketuk ikon Unduh (panah ke bawah di pojok kanan atas, di samping tombol keluar). Aplikasi akan membuat file Excel (.xlsx) berisi dua sheet ("Stok Barang" dan "Riwayat Transaksi") yang bisa langsung dibagikan ke WhatsApp, Google Drive, atau dibuka di Excel/Sheets.',
          ),
        ],
      ),
    );
  }

  Widget _buildGuideTile({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0EEF8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0284C7).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF0284C7), size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                content,
                style: const TextStyle(color: Color(0xFF475569), fontSize: 13, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}