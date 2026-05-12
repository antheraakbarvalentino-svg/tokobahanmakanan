import 'package:flutter_test/flutter_test.dart';
import 'package:tokobahanmakanan_1/models/barang.dart';
import 'package:tokobahanmakanan_1/models/item_transaksi.dart';
import 'package:tokobahanmakanan_1/models/transaksi.dart';

void main() {
  group('Unit Test - Perhitungan Total Belanja', () {
    test('Hitung total belanja dengan satu item', () {
      // Arrange
      final barang = Barang(nama: 'Beras 5kg', harga: 75000);
      final item = ItemTransaksi(barang: barang, jumlah: 2);
      final transaksi = Transaksi(
        id: 'test_TRX001',
        items: [item],
        nomorTransaksi: 'TRX001',
        status: StatusTransaksi.pending,
      );

      // Act
      final total = transaksi.hitungTotal();

      // Assert
      expect(total, equals(150000)); // 75000 * 2
    });

    test('Hitung total belanja dengan multiple items', () {
      // Arrange
      final barang1 = Barang(nama: 'Beras 5kg', harga: 75000);
      final barang2 = Barang(nama: 'Minyak Goreng 2L', harga: 28000);
      final item1 = ItemTransaksi(barang: barang1, jumlah: 1);
      final item2 = ItemTransaksi(barang: barang2, jumlah: 2);
      final transaksi = Transaksi(
        id: 'test_TRX002',
        items: [item1, item2],
        nomorTransaksi: 'TRX002',
        status: StatusTransaksi.pending,
      );

      // Act
      final total = transaksi.hitungTotal();

      // Assert
      expect(total, equals(131000)); // (75000 * 1) + (28000 * 2)
    });

    test('Hitung total belanja kosong harus 0', () {
      // Arrange
      final transaksi = Transaksi(
        id: 'test_TRX003',
        items: [],
        nomorTransaksi: 'TRX003',
        status: StatusTransaksi.pending,
      );

      // Act
      final total = transaksi.hitungTotal();

      // Assert
      expect(total, equals(0));
    });

    test('Hitung total dengan harga yang presisi', () {
      // Arrange
      final barang = Barang(nama: 'Item Promo', harga: 12500.50);
      final item = ItemTransaksi(barang: barang, jumlah: 4);
      final transaksi = Transaksi(
        id: 'test_TRX004',
        items: [item],
        nomorTransaksi: 'TRX004',
        status: StatusTransaksi.pending,
      );

      // Act
      final total = transaksi.hitungTotal();

      // Assert
      expect(total, equals(50002)); // 12500.50 * 4
    });

    test('Total tidak boleh negatif', () {
      // Arrange
      final barang = Barang(nama: 'Barang Positif', harga: 100);
      final item = ItemTransaksi(barang: barang, jumlah: 1);
      final transaksi = Transaksi(
        id: 'test_TRX005',
        items: [item],
        nomorTransaksi: 'TRX005',
        status: StatusTransaksi.pending,
      );

      // Act
      final total = transaksi.hitungTotal();

      // Assert
      expect(total, greaterThanOrEqualTo(0));
    });
  });

  group('Unit Test - Input Barang', () {
    test('Tambah barang dengan nama dan harga valid', () {
      // Arrange
      final barang = Barang(nama: 'Beras 5kg', harga: 75000);

      // Assert
      expect(barang.nama, equals('Beras 5kg'));
      expect(barang.harga, equals(75000));
    });

    test('Nama barang tidak boleh kosong', () {
      // Assert
      expect(
        () => Barang(nama: '', harga: 75000),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Harga barang tidak boleh negatif', () {
      // Assert
      expect(
        () => Barang(nama: 'Barang Promo', harga: -5000),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Harga barang boleh 0', () {
      // Arrange & Act
      final barang = Barang(nama: 'Barang Gratis', harga: 0);

      // Assert
      expect(barang.harga, equals(0));
    });

    test('Tambah item transaksi dengan jumlah valid', () {
      // Arrange
      final barang = Barang(nama: 'Telur Ayam 1kg', harga: 32000);
      final item = ItemTransaksi(barang: barang, jumlah: 5);

      // Assert
      expect(item.barang.nama, equals('Telur Ayam 1kg'));
      expect(item.jumlah, equals(5));
    });

    test('Jumlah item transaksi tidak boleh nol atau negatif', () {
      // Arrange
      final barang = Barang(nama: 'Gula Putih 1kg', harga: 12000);

      // Assert
      expect(
        () => ItemTransaksi(barang: barang, jumlah: 0),
        throwsA(isA<ArgumentError>()),
      );

      expect(
        () => ItemTransaksi(barang: barang, jumlah: -1),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Tambah barang ke transaksi', () {
      // Arrange
      final barang = Barang(nama: 'Beras 5kg', harga: 75000);
      final item = ItemTransaksi(barang: barang, jumlah: 1);
      final transaksi = Transaksi(
        id: 'test_TRX006',
        items: [],
        nomorTransaksi: 'TRX006',
        status: StatusTransaksi.pending,
      );

      // Act
      transaksi.tambahItem(item);

      // Assert
      expect(transaksi.items.length, equals(1));
      expect(transaksi.items.first, equals(item));
    });

    test('Nomor transaksi tidak boleh kosong', () {
      // Assert
      expect(
        () => Transaksi(id: 'test_bad', items: [], nomorTransaksi: '', status: StatusTransaksi.pending),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Multiple item dengan barang yang sama', () {
      // Arrange
      final barang = Barang(nama: 'Minyak Goreng 2L', harga: 28000);
      final item1 = ItemTransaksi(barang: barang, jumlah: 1);
      final item2 = ItemTransaksi(barang: barang, jumlah: 2);
      final transaksi = Transaksi(
        id: 'test_TRX007',
        items: [item1, item2],
        nomorTransaksi: 'TRX007',
        status: StatusTransaksi.pending,
      );

      // Assert
      expect(transaksi.items.length, equals(2));
      expect(transaksi.hitungTotal(), equals(84000)); // (28000 * 1) + (28000 * 2)
    });
  });
}
