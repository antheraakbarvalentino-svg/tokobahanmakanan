import 'package:flutter_test/flutter_test.dart';
import 'package:tokobahanmakanan_1/models/barang.dart';
import 'package:tokobahanmakanan_1/models/item_transaksi.dart';
import 'package:tokobahanmakanan_1/models/transaksi.dart';

void main() {
  group('Integration Test - Alur Transaksi Toko', () {
    test('Alur lengkap: Input barang → Transaksi → Total → Struk', () {
      // 1. INPUT BARANG
      final berasBarang = Barang(nama: 'Beras 5kg', harga: 75000);
      final minyakBarang = Barang(nama: 'Minyak Goreng 2L', harga: 28000);
      final telurasBarang = Barang(nama: 'Telur Ayam 1kg', harga: 32000);

      expect(berasBarang.nama, isNotEmpty);
      expect(berasBarang.harga, greaterThan(0));
      expect(minyakBarang.harga, greaterThan(0));
      expect(telurasBarang.harga, greaterThan(0));

      // 2. BUAT ITEM TRANSAKSI
      final itemBeras = ItemTransaksi(barang: berasBarang, jumlah: 2);
      final itemMinyak = ItemTransaksi(barang: minyakBarang, jumlah: 1);
      final itemTelur = ItemTransaksi(barang: telurasBarang, jumlah: 3);

      expect(itemBeras.subtotal, equals(150000)); // 75000 * 2
      expect(itemMinyak.subtotal, equals(28000)); // 28000 * 1
      expect(itemTelur.subtotal, equals(96000)); // 32000 * 3

      // 3. BUAT TRANSAKSI
      final transaksi = Transaksi(
        id: 'test_TRX_001',
        items: [itemBeras, itemMinyak, itemTelur],
        nomorTransaksi: 'TRX-2024-001',
        status: StatusTransaksi.pending,
      );

      expect(transaksi.items.length, equals(3));

      // 4. HITUNG TOTAL
      final total = transaksi.hitungTotal();
      final expectedTotal = 150000 + 28000 + 96000; // 274000

      expect(total, equals(expectedTotal));
      expect(total, greaterThan(0));

      // 5. GENERATE STRUK
      final struk = transaksi.generateStruk();

      expect(struk, isNotEmpty);
      expect(struk, contains('TOKO BAHAN MAKANAN'));
      expect(struk, contains('Beras 5kg'));
      expect(struk, contains('Minyak Goreng 2L'));
      expect(struk, contains('Telur Ayam 1kg'));
      expect(struk, contains('274000')); // Total harus ada di struk
      expect(struk, contains('TRX-2024-001')); // Nomor transaksi harus ada
    });

    test('Alur: Hapus item → Recalculate total', () {
      // 1. Buat transaksi dengan multiple items
      final barang1 = Barang(nama: 'Gula Putih 1kg', harga: 12000);
      final barang2 = Barang(nama: 'Garam Halus 500g', harga: 5000);

      final item1 = ItemTransaksi(barang: barang1, jumlah: 2);
      final item2 = ItemTransaksi(barang: barang2, jumlah: 3);

      final transaksi = Transaksi(
        id: 'test_TRX_002',
        items: [item1, item2],
        nomorTransaksi: 'TRX-2024-002',
        status: StatusTransaksi.pending,
      );

      final totalSebelum = transaksi.hitungTotal();
      expect(totalSebelum, equals(39000)); // (12000 * 2) + (5000 * 3)

      // 2. Hapus item pertama
      transaksi.hapusItem(0);

      // 3. Hitung total setelah hapus
      final totalSesudah = transaksi.hitungTotal();
      expect(totalSesudah, equals(15000)); // 5000 * 3

      expect(transaksi.items.length, equals(1));
    });

    test('Validasi: Tidak boleh ada nilai negatif dalam transaksi', () {
      final barang = Barang(nama: 'Item Valid', harga: 5000);
      final item = ItemTransaksi(barang: barang, jumlah: 10);
      final transaksi = Transaksi(
        id: 'test_TRX_003',
        items: [item],
        nomorTransaksi: 'TRX-2024-003',
        status: StatusTransaksi.pending,
      );

      final total = transaksi.hitungTotal();
      expect(total, greaterThanOrEqualTo(0));


      for (var item in transaksi.items) {
        expect(item.barang.harga, isNonNegative);
        expect(item.jumlah, greaterThan(0));
      }
    });

    test('Alur kompleks: Multiple transaksi berbeda', () {
      // Transaksi 1
      final transaksi1Items = [
        ItemTransaksi(
          barang: Barang(nama: 'Beras 5kg', harga: 75000),
          jumlah: 1,
        ),
        ItemTransaksi(
          barang: Barang(nama: 'Minyak Goreng 2L', harga: 28000),
          jumlah: 2,
        ),
      ];
      final transaksi1 = Transaksi(
        id: 'test_TRX_101',
        items: transaksi1Items,
        nomorTransaksi: 'TRX-001',
        status: StatusTransaksi.pending,
      );

      // Transaksi 2
      final transaksi2Items = [
        ItemTransaksi(
          barang: Barang(nama: 'Telur Ayam 1kg', harga: 32000),
          jumlah: 3,
        ),
        ItemTransaksi(
          barang: Barang(nama: 'Gula Putih 1kg', harga: 12000),
          jumlah: 1,
        ),
      ];
      final transaksi2 = Transaksi(
        id: 'test_TRX_102',
        items: transaksi2Items,
        nomorTransaksi: 'TRX-002',
        status: StatusTransaksi.pending,
      );

      final total1 = transaksi1.hitungTotal();
      final total2 = transaksi2.hitungTotal();

      expect(total1, equals(131000)); // (75000 * 1) + (28000 * 2)
      expect(total2, equals(108000)); // (32000 * 3) + (12000 * 1)

      // Validasi struk berbeda
      final struk1 = transaksi1.generateStruk();
      final struk2 = transaksi2.generateStruk();

      expect(struk1, contains('TRX-001'));
      expect(struk2, contains('TRX-002'));
      expect(struk1, contains('131000'));
      expect(struk2, contains('108000'));
    });

    test('Alur: Transaksi kosong → Tambah item → Total berubah', () {
      final transaksi = Transaksi(
        id: 'test_TRX_999',
        items: [],
        nomorTransaksi: 'TRX-2024-KOSONG',
        status: StatusTransaksi.pending,
      );

      // Total awal harus 0
      expect(transaksi.hitungTotal(), equals(0));

      // Tambah item pertama
      final barang = Barang(nama: 'Tepung Terigu 1kg', harga: 8000);
      final item = ItemTransaksi(barang: barang, jumlah: 5);
      transaksi.tambahItem(item);

      // Total sekarang harus 40000
      expect(transaksi.hitungTotal(), equals(40000));
      expect(transaksi.items.length, equals(1));
    });

    test('Struk format dan content validation', () {
      final barang = Barang(nama: 'Test Item', harga: 10000);
      final item = ItemTransaksi(barang: barang, jumlah: 1);
      final transaksi = Transaksi(
        id: 'test_TRX_VALIDATE',
        items: [item],
        nomorTransaksi: 'TRX-VALIDATE',
        status: StatusTransaksi.pending,
      );

      final struk = transaksi.generateStruk();

      // Validasi format struk
      expect(struk.contains('═'), true); // Ada border
      expect(struk.contains('TOKO BAHAN MAKANAN'), true); // Ada judul
      expect(struk.contains('Nomor Transaksi'), true); // Ada nomor transaksi
      expect(struk.contains('Tanggal'), true); // Ada tanggal
      expect(struk.contains('Barang'), true); // Ada header barang
      expect(struk.contains('TOTAL'), true); // Ada kata TOTAL
      expect(struk.contains('Rp'), true); // Ada format rupiah
      expect(struk.contains('Terima Kasih'), true); // Ada ucapan terima kasih
    });
  });
}
