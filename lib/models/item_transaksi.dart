import 'barang.dart';

/// Model untuk merepresentasikan item dalam transaksi
class ItemTransaksi {
  final Barang barang;
  final int jumlah;

  ItemTransaksi({
    required this.barang,
    required this.jumlah,
  }) {
    // Validasi: jumlah tidak boleh negatif atau nol
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah harus lebih dari 0');
    }
  }

  /// Factory constructor untuk membuat ItemTransaksi dari JSON
  factory ItemTransaksi.fromJson(Map<String, dynamic> json) {
    return ItemTransaksi(
      barang: Barang.fromJson(json['barang'] as Map<String, dynamic>),
      jumlah: json['jumlah'] as int,
    );
  }

  /// Method untuk mengkonversi ItemTransaksi ke JSON
  Map<String, dynamic> toJson() {
    return {
      'barang': barang.toJson(),
      'jumlah': jumlah,
    };
  }

  /// Menghitung subtotal untuk item ini
  double get subtotal => barang.harga * jumlah;

  @override
  String toString() =>
      'ItemTransaksi(barang: ${barang.nama}, jumlah: $jumlah, subtotal: $subtotal)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemTransaksi &&
          runtimeType == other.runtimeType &&
          barang == other.barang &&
          jumlah == other.jumlah;

  @override
  int get hashCode => barang.hashCode ^ jumlah.hashCode;
}
