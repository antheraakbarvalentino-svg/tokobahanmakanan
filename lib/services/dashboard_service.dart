import 'produk_service.dart';
import 'transaksi_service.dart';

/// Service untuk dashboard dan statistik
class DashboardService {
  final produkService = ProdukService();
  final transaksiService = TransaksiService();

  /// Get statistik dashboard
  Future<Map<String, dynamic>> getStatistik() async {
    try {
      final produks = await produkService.getProduk();
      final transaksiHariIni = await transaksiService.getTransaksiHariIni();
      final transaksiBulanIni = await transaksiService.getTransaksiBulanIni();
      final produkMenupis = await produkService.getProdukMenupis();

      final totalPendapatanHariIni =
          transaksiHariIni.fold(0.0, (sum, t) => sum + t.hitungTotal());
      final totalPendapatanBulanIni =
          transaksiBulanIni.fold(0.0, (sum, t) => sum + t.hitungTotal());

      return {
        'totalProduk': produks.length,
        'totalTransaksiHariIni': transaksiHariIni.length,
        'totalTransaksiBulanIni': transaksiBulanIni.length,
        'totalPendapatanHariIni': totalPendapatanHariIni,
        'totalPendapatanBulanIni': totalPendapatanBulanIni,
        'produkMenupis': produkMenupis.length,
        'totalStok': produks.fold(0, (sum, p) => sum + p.stok),
      };
    } catch (e) {
      print('Error getting statistics: $e');
      return {};
    }
  }

  /// Get data chart penjualan per hari (7 hari terakhir)
  Future<List<Map<String, dynamic>>> getChartPenjualanPerHari() async {
    try {
      final now = DateTime.now();
      final hasil = <Map<String, dynamic>>[];

      for (int i = 6; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        final startOfDay = DateTime(date.year, date.month, date.day);
        final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

        final transaksis =
            await transaksiService.getTransaksiByDateRange(startOfDay, endOfDay);
        final total =
            transaksis.fold(0.0, (sum, t) => sum + t.hitungTotal());

        hasil.add({
          'hari': 'D${i + 1}',
          'tanggal': '${date.day}/${date.month}',
          'total': total,
          'jumlah': transaksis.length,
        });
      }

      return hasil;
    } catch (e) {
      print('Error getting chart data: $e');
      return [];
    }
  }

  /// Get data chart penjualan per kategori
  Future<List<Map<String, dynamic>>> getChartPenjualanPerKategori() async {
    try {
      final transaksis = await transaksiService.getTransaksiBulanIni();
      final kategoris = <String, double>{};

      for (var transaksi in transaksis) {
        for (var item in transaksi.items) {
          final kategori =
              'Lainnya'; // Karena Barang tidak punya kategori, kita gunakan default
          kategoris[kategori] =
              (kategoris[kategori] ?? 0) + item.subtotal;
        }
      }

      return kategoris.entries
          .map((e) => {'kategori': e.key, 'total': e.value})
          .toList();
    } catch (e) {
      print('Error getting category chart: $e');
      return [];
    }
  }

  /// Get produk terlaris
  Future<List<Map<String, dynamic>>> getProdukTerlaris() async {
    try {
      final transaksis = await transaksiService.getTransaksiBulanIni();
      final produkTerjual = <String, int>{};

      for (var transaksi in transaksis) {
        for (var item in transaksi.items) {
          final nama = item.barang.nama;
          produkTerjual[nama] = (produkTerjual[nama] ?? 0) + item.jumlah;
        }
      }

      final hasil = produkTerjual.entries
          .map((e) => {'nama': e.key, 'terjual': e.value})
          .toList();
      hasil.sort((a, b) => (b['terjual'] as int).compareTo(a['terjual'] as int));
      return hasil.take(5).toList();
    } catch (e) {
      print('Error getting top products: $e');
      return [];
    }
  }

  /// Get aktivitas terbaru
  Future<List<Map<String, dynamic>>> getAktivitasTerbaru() async {
    try {
      final transaksis = await transaksiService.getAktivitasTerbaru(limit: 10);
      return transaksis.map((t) {
        return {
          'id': t.id,
          'nomorTransaksi': t.nomorTransaksi,
          'tanggal': t.tanggal,
          'total': t.hitungTotal(),
          'itemCount': t.items.length,
          'status': t.status.name,

        };
      }).toList();
    } catch (e) {
      print('Error getting activities: $e');
      return [];
    }
  }

  /// Get summary dashboard untuk role
  Future<Map<String, dynamic>> getDashboardSummary() async {
    try {
      final stats = await getStatistik();
      final chartHarian = await getChartPenjualanPerHari();
      final produkTerlaris = await getProdukTerlaris();
      final aktivitas = await getAktivitasTerbaru();
      final produks = await produkService.getProduk();
      final produkMenupis = await produkService.getProdukMenupis();

      return {
        'statistik': stats,
        'chartHarian': chartHarian,
        'produkTerlaris': produkTerlaris,
        'aktivitas': aktivitas,
        'produkMenupis': produkMenupis
            .map((p) => {
                  'id': p.id,
                  'nama': p.nama,
                  'stok': p.stok,
                  'stokMinimal': p.stokMinimal,
                })
            .toList(),
      };
    } catch (e) {
      print('Error getting dashboard summary: $e');
      return {};
    }
  }
}
