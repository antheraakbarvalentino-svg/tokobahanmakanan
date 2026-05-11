/// Model untuk merepresentasikan produk di toko
class Produk {
  final String id;
  final String nama;
  final double harga;
  int stok;
  final int stokMinimal;
  final String kategori;
  final String? deskripsi;
  final DateTime dibuat;
  final DateTime? diperbarui;

  Produk({
    required this.id,
    required this.nama,
    required this.harga,
    required this.stok,
    required this.stokMinimal,
    required this.kategori,
    this.deskripsi,
    DateTime? dibuat,
    this.diperbarui,
  }) : dibuat = dibuat ?? DateTime.now() {
    if (nama.isEmpty) {
      throw ArgumentError('Nama produk tidak boleh kosong');
    }
    if (harga < 0) {
      throw ArgumentError('Harga tidak boleh negatif');
    }
    if (stok < 0) {
      throw ArgumentError('Stok tidak boleh negatif');
    }
    if (stokMinimal < 0) {
      throw ArgumentError('Stok minimal tidak boleh negatif');
    }
  }

  /// Cek apakah stok menipis
  bool get stokMenupis => stok <= stokMinimal;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'harga': harga,
      'stok': stok,
      'stokMinimal': stokMinimal,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'dibuat': dibuat.toIso8601String(),
      'diperbarui': diperbarui?.toIso8601String(),
    };
  }

  /// Create from JSON
  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: json['id'] as String,
      nama: json['nama'] as String,
      harga: (json['harga'] as num).toDouble(),
      stok: json['stok'] as int,
      stokMinimal: json['stokMinimal'] as int,
      kategori: json['kategori'] as String,
      deskripsi: json['deskripsi'] as String?,
      dibuat: DateTime.parse(json['dibuat'] as String),
      diperbarui: json['diperbarui'] != null
          ? DateTime.parse(json['diperbarui'] as String)
          : null,
    );
  }

  /// Copy with modifications
  Produk copyWith({
    String? id,
    String? nama,
    double? harga,
    int? stok,
    int? stokMinimal,
    String? kategori,
    String? deskripsi,
    DateTime? dibuat,
    DateTime? diperbarui,
  }) {
    return Produk(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      stokMinimal: stokMinimal ?? this.stokMinimal,
      kategori: kategori ?? this.kategori,
      deskripsi: deskripsi ?? this.deskripsi,
      dibuat: dibuat ?? this.dibuat,
      diperbarui: diperbarui ?? this.diperbarui,
    );
  }

  @override
  String toString() => 'Produk(id: $id, nama: $nama, stok: $stok, harga: $harga)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Produk && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
