import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/produk.dart';

/// Service untuk manajemen produk
class ProdukService {
  static const String _produksKey = 'produks';

  /// Get semua produk
  Future<List<Produk>> getProduk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final produksJson = prefs.getString(_produksKey) ?? '[]';
      final List<dynamic> produksList = jsonDecode(produksJson);
      return produksList
          .map((p) => Produk.fromJson(p as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting products: $e');
      return [];
    }
  }

  /// Get produk berdasarkan ID
  Future<Produk?> getProdukById(String id) async {
    try {
      final produks = await getProduk();
      return produks.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Tambah produk baru
  Future<bool> tambahProduk(Produk produk) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final produks = await getProduk();
      
      // Cek duplikasi
      if (produks.any((p) => p.id == produk.id)) {
        return false;
      }
      
      produks.add(produk);
      final jsonList = produks.map((p) => p.toJson()).toList();
      await prefs.setString(_produksKey, jsonEncode(jsonList));
      return true;
    } catch (e) {
      print('Error adding product: $e');
      return false;
    }
  }

  /// Update produk
  Future<bool> updateProduk(Produk produk) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final produks = await getProduk();
      
      final index = produks.indexWhere((p) => p.id == produk.id);
      if (index == -1) return false;
      
      produks[index] = produk;
      final jsonList = produks.map((p) => p.toJson()).toList();
      await prefs.setString(_produksKey, jsonEncode(jsonList));
      return true;
    } catch (e) {
      print('Error updating product: $e');
      return false;
    }
  }

  /// Hapus produk
  Future<bool> hapusProduk(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final produks = await getProduk();
      
      produks.removeWhere((p) => p.id == id);
      final jsonList = produks.map((p) => p.toJson()).toList();
      await prefs.setString(_produksKey, jsonEncode(jsonList));
      return true;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    }
  }

  /// Update stok produk
  Future<bool> updateStok(String id, int jumlah) async {
    try {
      final produk = await getProdukById(id);
      if (produk == null) return false;
      
      final updated = produk.copyWith(stok: jumlah);
      return await updateProduk(updated);
    } catch (e) {
      print('Error updating stock: $e');
      return false;
    }
  }

  /// Kurangi stok produk
  Future<bool> kurangiStok(String id, int jumlah) async {
    try {
      final produk = await getProdukById(id);
      if (produk == null || produk.stok < jumlah) return false;
      
      final updated = produk.copyWith(stok: produk.stok - jumlah);
      return await updateProduk(updated);
    } catch (e) {
      print('Error reducing stock: $e');
      return false;
    }
  }

  /// Tambah stok produk
  Future<bool> tambahStok(String id, int jumlah) async {
    try {
      final produk = await getProdukById(id);
      if (produk == null) return false;
      
      final updated = produk.copyWith(stok: produk.stok + jumlah);
      return await updateProduk(updated);
    } catch (e) {
      print('Error adding stock: $e');
      return false;
    }
  }

  /// Get produk dengan stok menipis
  Future<List<Produk>> getProdukMenupis() async {
    try {
      final produks = await getProduk();
      return produks.where((p) => p.stokMenupis).toList();
    } catch (e) {
      return [];
    }
  }

  /// Initialize default products jika belum ada
  Future<void> initializeDefaultProducts() async {
    try {
      final produks = await getProduk();
      if (produks.isNotEmpty) return;
      
      final defaultProduks = [
        Produk(
          id: 'produk_1',
          nama: 'Beras Premium 5kg',
          harga: 85000,
          stok: 50,
          stokMinimal: 10,
          kategori: 'Beras',
        ),
        Produk(
          id: 'produk_2',
          nama: 'Minyak Goreng 2L',
          harga: 28000,
          stok: 30,
          stokMinimal: 5,
          kategori: 'Minyak',
        ),
        Produk(
          id: 'produk_3',
          nama: 'Tepung Terigu 1kg',
          harga: 8000,
          stok: 100,
          stokMinimal: 20,
          kategori: 'Tepung',
        ),
        Produk(
          id: 'produk_4',
          nama: 'Telur Ayam 1kg',
          harga: 32000,
          stok: 40,
          stokMinimal: 10,
          kategori: 'Telur',
        ),
        Produk(
          id: 'produk_5',
          nama: 'Gula Putih 1kg',
          harga: 12000,
          stok: 60,
          stokMinimal: 15,
          kategori: 'Gula',
        ),
        Produk(
          id: 'produk_6',
          nama: 'Garam Halus 500g',
          harga: 5000,
          stok: 80,
          stokMinimal: 20,
          kategori: 'Garam',
        ),
        Produk(
          id: 'produk_7',
          nama: 'Mentega 500g',
          harga: 45000,
          stok: 25,
          stokMinimal: 8,
          kategori: 'Lemak',
        ),
        Produk(
          id: 'produk_8',
          nama: 'Susu Cair 1L',
          harga: 22000,
          stok: 45,
          stokMinimal: 10,
          kategori: 'Susu',
        ),
        Produk(
          id: 'produk_9',
          nama: 'Keju Parut 250g',
          harga: 35000,
          stok: 20,
          stokMinimal: 5,
          kategori: 'Keju',
        ),
        Produk(
          id: 'produk_10',
          nama: 'Bawang Putih 500g',
          harga: 15000,
          stok: 35,
          stokMinimal: 10,
          kategori: 'Bumbu',
        ),
      ];
      
      for (var produk in defaultProduks) {
        await tambahProduk(produk);
      }
    } catch (e) {
      print('Error initializing default products: $e');
    }
  }
}
