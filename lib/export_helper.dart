import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportHelper {
  static Future<void> exportToExcel({
    required String namaToko,
    required List daftarBarang,
    required List riwayat,
  }) async {
    var excel = Excel.createExcel();

    // --- SHEET 1: STOK BARANG ---
    String sheetStokName = 'Stok Barang';
    excel.rename('Sheet1', sheetStokName);
    Sheet sheetStok = excel[sheetStokName];

    sheetStok.appendRow([
      TextCellValue('No'),
      TextCellValue('Nama Barang'),
      TextCellValue('Kategori'),
      TextCellValue('Stok Saat Ini'),
      TextCellValue('Status'),
    ]);

    for (int i = 0; i < daftarBarang.length; i++) {
      final b = daftarBarang[i];
      int stok = b['stok'] as int;
      sheetStok.appendRow([
        IntCellValue(i + 1),
        TextCellValue(b['nama']?.toString() ?? ''),
        TextCellValue(b['kategori']?.toString() ?? ''),
        IntCellValue(stok),
        TextCellValue(stok < 20 ? 'Stok Menipis' : 'Aman'),
      ]);
    }

    // --- SHEET 2: RIWAYAT TRANSAKSI ---
    Sheet sheetRiwayat = excel['Riwayat Transaksi'];

    sheetRiwayat.appendRow([
      TextCellValue('No'),
      TextCellValue('Waktu'),
      TextCellValue('Nama Barang'),
      TextCellValue('Jenis Transaksi'),
      TextCellValue('Jumlah'),
      TextCellValue('Lokasi GPS'),
    ]);

    for (int i = 0; i < riwayat.length; i++) {
      final r = riwayat[i];
      sheetRiwayat.appendRow([
        IntCellValue(i + 1),
        TextCellValue(r['waktu']?.toString() ?? ''),
        TextCellValue(r['barang']?.toString() ?? ''),
        TextCellValue(r['tipe']?.toString() ?? ''),
        TextCellValue(r['jumlah']?.toString() ?? ''),
        TextCellValue(r['lokasi']?.toString() ?? ''),
      ]);
    }

    // Simpan ke folder sementara lalu buka menu Share / Buka di Sheets/Excel
    final directory = await getTemporaryDirectory();
    final safeNamaToko = namaToko.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final filePath = '${directory.path}/Laporan_Inventaris_$safeNamaToko.xlsx';

    final fileBytes = excel.encode();
    if (fileBytes != null) {
      final file = File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Laporan Inventaris Air Mineral - $namaToko',
      );
    }
  }
}