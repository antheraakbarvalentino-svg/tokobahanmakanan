import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaksi.dart';

/// Service untuk manajemen transaksi
class TransaksiService {
  static const String _transaksisKey = 'transaksis';


  /// Get semua transaksi
  Future<List<Transaksi>> getTransaksi() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transaksisJson = prefs.getString(_transaksisKey) ?? '[]';
      final List<dynamic> transaksisList = jsonDecode(transaksisJson);
      return transaksisList
          .map((t) => Transaksi.fromJson(t as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting transactions: $e');
      return [];
    }
  }

  /// Get transaksi berdasarkan ID
  Future<Transaksi?> getTransaksiById(String id) async {
    try {
      final transaksis = await getTransaksi();
      return transaksis.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Tambah transaksi baru
  Future<bool> tambahTransaksi(Transaksi transaksi) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transaksis = await getTransaksi();
      
      transaksis.add(transaksi);
      final jsonList = transaksis.map((t) => t.toJson()).toList();
      await prefs.setString(_transaksisKey, jsonEncode(jsonList));
      return true;
    } catch (e) {
      print('Error adding transaction: $e');
      return false;
    }
  }

  /// Update status transaksi
  Future<bool> updateStatusTransaksi(String id, StatusTransaksi status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transaksis = await getTransaksi();
      
      final index = transaksis.indexWhere((t) => t.id == id);
      if (index == -1) return false;
      
      final transaksi = transaksis[index];
      transaksis[index] = Transaksi(
        id: transaksi.id,
        items: transaksi.items,
        nomorTransaksi: transaksi.nomorTransaksi,
        status: status,
        namaPembeli: transaksi.namaPembeli,
        diskon: transaksi.diskon,
        pajak: transaksi.pajak,
        tanggal: transaksi.tanggal,
      );
      
      final jsonList = transaksis.map((t) => t.toJson()).toList();
      await prefs.setString(_transaksisKey, jsonEncode(jsonList));
      return true;
    } catch (e) {
      print('Error updating transaction status: $e');
      return false;
    }
  }

  /// Get transaksi hari ini
  Future<List<Transaksi>> getTransaksiHariIni() async {
    try {
      final transaksis = await getTransaksi();
      final now = DateTime.now();
      return transaksis.where((t) {
        return t.tanggal.year == now.year &&
            t.tanggal.month == now.month &&
            t.tanggal.day == now.day &&
            t.status == StatusTransaksi.selesai;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get transaksi bulan ini
  Future<List<Transaksi>> getTransaksiBulanIni() async {
    try {
      final transaksis = await getTransaksi();
      final now = DateTime.now();
      return transaksis.where((t) {
        return t.tanggal.year == now.year &&
            t.tanggal.month == now.month &&
            t.status == StatusTransaksi.selesai;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get total transaksi hari ini
  Future<double> getTotalTransaksiHariIni() async {
    try {
      final transaksis = await getTransaksiHariIni();
      return transaksis.fold<double>(0.0, (sum, t) => sum + t.hitungTotalAkhir());
    } catch (e) {
      return 0.0;
    }
  }

  /// Get total transaksi bulan ini
  Future<double> getTotalTransaksiBulanIni() async {
    try {
      final transaksis = await getTransaksiBulanIni();
      return transaksis.fold<double>(0.0, (sum, t) => sum + t.hitungTotalAkhir());
    } catch (e) {
      return 0.0;
    }
  }


  /// Get jumlah transaksi hari ini
  Future<int> getJumlahTransaksiHariIni() async {
    try {
      final transaksis = await getTransaksiHariIni();
      return transaksis.length;
    } catch (e) {
      return 0;
    }
  }

  /// Generate nomor transaksi
  String generateNomorTransaksi() {
    return 'TRX${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Get transaksi berdasarkan range tanggal
  Future<List<Transaksi>> getTransaksiByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final transaksis = await getTransaksi();
      return transaksis.where((t) {
        return t.tanggal.isAfter(startDate) &&
            t.tanggal.isBefore(endDate.add(const Duration(days: 1))) &&
            t.status == StatusTransaksi.selesai;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get aktivitas transaksi terbaru
  Future<List<Transaksi>> getAktivitasTerbaru({int limit = 10}) async {
    try {
      final transaksis = await getTransaksi();
      transaksis.sort((a, b) => b.tanggal.compareTo(a.tanggal));
      return transaksis.take(limit).toList();
    } catch (e) {
      return [];
    }
  }
}
