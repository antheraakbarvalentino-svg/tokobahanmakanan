import 'package:intl/intl.dart';
import 'item_transaksi.dart';

/// Status transaksi
enum StatusTransaksi { pending, selesai, batal }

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
  final String? userIdKasir;
  final String? namaPembeli;
  StatusTransaksi status;
  double? diskon;
  double? pajak;

  Transaksi({
    required this.id,
    required this.items,
    required this.nomorTransaksi,
    this.userIdKasir,
    this.namaPembeli,
    DateTime? tanggal,
    this.status = StatusTransaksi.selesai,
    this.diskon,
    this.pajak,
  }) : tanggal = tanggal ?? DateTime.now() {
    if (nomorTransaksi.isEmpty) {
      throw ArgumentError('Nomor transaksi tidak boleh kosong');
    }
  }

  /// Menghitung total belanja dari semua items
  double hitungTotal() {
    if (items.isEmpty) {
      return 0;
    }
    double total = items.fold(0.0, (sum, item) => sum + item.subtotal);
    if (diskon != null && diskon! > 0) {
      total -= diskon!;
    }
    if (pajak != null && pajak! > 0) {
      total += pajak!;
    }
    return total;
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

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomorTransaksi': nomorTransaksi,
      'tanggal': tanggal.toIso8601String(),
      'userIdKasir': userIdKasir,
      'namaPembeli': namaPembeli,
      'status': status.toString().split('.').last,
      'items': items.map((i) => {
        'barangNama': i.barang.nama,
        'barangHarga': i.barang.harga,
        'jumlah': i.jumlah,
      }).toList(),
      'diskon': diskon,
      'pajak': pajak,
      'total': hitungTotal(),
    };
  }

  /// Create from JSON
  factory Transaksi.fromJson(Map<String, dynamic> json) {
    return Transaksi(
      id: json['id'] as String,
      nomorTransaksi: json['nomorTransaksi'] as String,
      tanggal: DateTime.parse(json['tanggal'] as String),
      userIdKasir: json['userIdKasir'] as String?,
      namaPembeli: json['namaPembeli'] as String?,
      status: _parseStatus(json['status'] as String?),
      diskon: (json['diskon'] as num?)?.toDouble(),
      pajak: (json['pajak'] as num?)?.toDouble(),
      items: [],
    );
  }

  static StatusTransaksi _parseStatus(String? status) {
    switch (status) {
      case 'pending':
        return StatusTransaksi.pending;
      case 'batal':
        return StatusTransaksi.batal;
      default:
        return StatusTransaksi.selesai;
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
    struk.writeln('');

    struk.writeln('───────────────────────────────────');
    struk.writeln('Barang              Qty    Harga');
    struk.writeln('───────────────────────────────────');

    for (var item in items) {
      final namaBarang = item.barang.nama;
      final qty = item.jumlah.toString();
      final subtotal = 'Rp ${item.subtotal.toStringAsFixed(0)}';

      struk.writeln(
          '${namaBarang.padRight(15)} ${qty.padLeft(3)}x ${subtotal.padLeft(12)}');
    }

    struk.writeln('───────────────────────────────────');

    if (diskon != null && diskon! > 0) {
      final diskonText = 'Rp ${diskon!.toStringAsFixed(0)}';
      struk.writeln('Diskon${' ' * 17}${diskonText.padLeft(12)}');
    }

    if (pajak != null && pajak! > 0) {
      final pajakText = 'Rp ${pajak!.toStringAsFixed(0)}';
      struk.writeln('Pajak${' ' * 19}${pajakText.padLeft(12)}');
    }

    final total = hitungTotal();
    final totalText = 'Rp ${total.toStringAsFixed(0)}';
    struk.writeln('TOTAL${' ' * 20}${totalText.padLeft(12)}');

    struk.writeln('═══════════════════════════════════');
    struk.writeln('Terima Kasih atas Pembelian Anda');
    struk.writeln('═══════════════════════════════════');

    return struk.toString();
  }

  @override
  String toString() => 'Transaksi(nomorTransaksi: $nomorTransaksi, total: ${hitungTotal()})';
}
