/// Model untuk merepresentasikan barang di toko
class Barang {
  final String nama;
  final double harga;

  Barang({
    required this.nama,
    required this.harga,
  }) {
    // Validasi: tidak boleh ada nilai negatif
    if (harga < 0) {
      throw ArgumentError('Harga tidak boleh negatif');
    }
    if (nama.isEmpty) {
      throw ArgumentError('Nama barang tidak boleh kosong');
    }
  }

  /// Factory constructor untuk membuat Barang dari JSON
  factory Barang.fromJson(Map<String, dynamic> json) {
    return Barang(
      nama: json['nama'] as String,
      harga: (json['harga'] as num).toDouble(),
    );
  }

  /// Method untuk mengkonversi Barang ke JSON
  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'harga': harga,
    };
  }

  @override
  String toString() => 'Barang(nama: $nama, harga: $harga)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Barang &&
          runtimeType == other.runtimeType &&
          nama == other.nama &&
          harga == other.harga;

  @override
  int get hashCode => nama.hashCode ^ harga.hashCode;
}
