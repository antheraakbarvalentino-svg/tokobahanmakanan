import 'package:intl/intl.dart';
import 'item_transaksi.dart';

/// Enum untuk status transaksi
enum StatusTransaksi {
  pending,
  selesai,
  batal,
}

/// Extension untuk mendapatkan display name dari status
extension StatusTransaksiExtension on StatusTransaksi {
  String get displayName {
    switch (this) {
      case StatusTransaksi.pending:
        return 'Pending';
      case StatusTransaksi.selesai:
        return 'Selesai';
      case StatusTransaksi.batal:
        return 'Batal';
    }
  }
}

/// Model untuk merepresentasikan transaksi
class Transaksi {
  final String id;
  final List<ItemTransaksi> items;
  final DateTime tanggal;
  final String nomorTransaksi;
  final StatusTransaksi status;
  final String? namaPembeli;
  final double? diskon;
  final double? pajak;

  Transaksi({
    required this.id,
    required this.items,
    required this.nomorTransaksi,
    required this.status,
    this.namaPembeli,
    this.diskon,
    this.pajak,
    DateTime? tanggal,
  }) : tanggal = tanggal ?? DateTime.now() {
    if (nomorTransaksi.isEmpty) {
      throw ArgumentError('Nomor transaksi tidak boleh kosong');
    }
  }

  /// Factory constructor untuk membuat Transaksi dari JSON
  factory Transaksi.fromJson(Map<String, dynamic> json) {
    return Transaksi(
      id: json['id'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => ItemTransaksi.fromJson(item as Map<String, dynamic>))
          .toList(),
      tanggal: DateTime.parse(json['tanggal'] as String),
      nomorTransaksi: json['nomorTransaksi'] as String,
      status: StatusTransaksi.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => StatusTransaksi.pending,
      ),
      namaPembeli: json['namaPembeli'] as String?,
      diskon: json['diskon'] as double?,
      pajak: json['pajak'] as double?,
    );
  }

  /// Method untuk mengkonversi Transaksi ke JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'tanggal': tanggal.toIso8601String(),
      'nomorTransaksi': nomorTransaksi,
      'status': status.name,
      'namaPembeli': namaPembeli,
      'diskon': diskon,
      'pajak': pajak,
    };
  }

  /// Menghitung total belanja dari semua items
  double hitungTotal() {
    if (items.isEmpty) {
      return 0;
    }
    return items.fold(0, (sum, item) => sum + item.subtotal);
  }

  /// Menghitung total akhir setelah diskon dan pajak
  double hitungTotalAkhir() {
    double subtotal = hitungTotal();
    double total = subtotal;
    if (diskon != null) {
      total -= diskon!;
    }
    if (pajak != null) {
      total += pajak!;
    }
    return total < 0 ? 0 : total;
  }

  /// Menambahkan item ke dalam transaksi
  void tambahItem(ItemTransaksi item) {
    items.add(item);
  }

  /// Menghapus item dari transaksi berdasarkan index
  void hapusItem(int index) {
    if (index >= 0 && index < items.length) {
      items.removeAt(index);
    }
  }

  /// Generate struk pembelian
  String generateStruk() {
    StringBuffer struk = StringBuffer();

    struk.writeln('═══════════════════════════════════');
    struk.writeln('     TOKO BAHAN MAKANAN');
    struk.writeln('═══════════════════════════════════');
    struk.writeln('');

    struk.writeln('Nomor Transaksi: $nomorTransaksi');
    struk.writeln('Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(tanggal)}');
    if (namaPembeli != null && namaPembeli!.isNotEmpty) {
      struk.writeln('Pembeli: $namaPembeli');
    }
    struk.writeln('Status: ${status.displayName}');
    struk.writeln('');

    struk.writeln('───────────────────────────────────');
    struk.writeln('Barang              Qty  Harga   Subtotal');
    struk.writeln('───────────────────────────────────');

    for (var item in items) {
      final namaBarang = item.barang.nama;
      final qty = item.jumlah.toString();
      final harga = 'Rp ${item.barang.harga.toStringAsFixed(0)}';
      final subtotal = 'Rp ${item.subtotal.toStringAsFixed(0)}';

      // Format: nama barang | qty | harga per unit | subtotal
      struk.writeln(
          '${namaBarang.padRight(15)} ${qty.padLeft(3)} ${harga.padLeft(8)} ${subtotal.padLeft(10)}');
    }

    struk.writeln('───────────────────────────────────');

    final subtotalItems = hitungTotal();
    final subtotalText = 'Rp ${subtotalItems.toStringAsFixed(0)}';
    struk.writeln('SUBTOTAL${' ' * 16}${subtotalText.padLeft(12)}');

    double totalAkhir = subtotalItems;

    if (diskon != null && diskon! > 0) {
      final diskonText = 'Rp ${diskon!.toStringAsFixed(0)}';
      struk.writeln('DISKON${' ' * 18}${diskonText.padLeft(12)}');
      totalAkhir -= diskon!;
    }

    if (pajak != null && pajak! > 0) {
      final pajakText = 'Rp ${pajak!.toStringAsFixed(0)}';
      struk.writeln('PAJAK${' ' * 19}${pajakText.padLeft(12)}');
      totalAkhir += pajak!;
    }

    struk.writeln('───────────────────────────────────');

    final totalText = 'Rp ${totalAkhir.toStringAsFixed(0)}';
    struk.writeln('TOTAL${' ' * 20}${totalText.padLeft(12)}');

    struk.writeln('═══════════════════════════════════');
    struk.writeln('Terima Kasih atas Pembelian Anda');
    struk.writeln('═══════════════════════════════════');

    return struk.toString();
  }

  @override
  String toString() => 'Transaksi(nomorTransaksi: $nomorTransaksi, total: ${hitungTotal()})';
}
