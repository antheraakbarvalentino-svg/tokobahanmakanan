import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../services/dashboard_service.dart';

// fl_chart version safety: use fully-qualified LineChart widgets


class DashboardPage extends StatefulWidget {
  final User user;

  const DashboardPage({super.key, required this.user});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Helper to render chart line

  final dashboardService = DashboardService();
  late Future<Map<String, dynamic>> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = dashboardService.getDashboardSummary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _dashboardFuture = dashboardService.getDashboardSummary();
          });
        },
        child: FutureBuilder<Map<String, dynamic>>(
          future: _dashboardFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return const Center(child: Text('Gagal memuat dashboard'));
            }

            final data = snapshot.data!;
            final stats = data['statistik'] as Map<String, dynamic>? ?? {};
            final chartData =
                data['chartHarian'] as List<dynamic>? ?? [];
            final produkTerlaris =
                data['produkTerlaris'] as List<dynamic>? ?? [];
            final aktivitas = data['aktivitas'] as List<dynamic>? ?? [];
            final produkMenupis = data['produkMenupis'] as List<dynamic>? ?? [];

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Greeting
                _buildGreeting(),
                const SizedBox(height: 24),

                // Statistics Cards
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatCard(
                      title: 'Total Produk',
                      value: '${stats['totalProduk'] ?? 0}',
                      color: Colors.blue,
                      icon: Icons.inventory,
                    ),
                    _buildStatCard(
                      title: 'Transaksi Hari Ini',
                      value: '${stats['totalTransaksiHariIni'] ?? 0}',
                      color: Colors.orange,
                      icon: Icons.receipt,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatCard(
                      title: 'Pendapatan Hari Ini',
                      value: _formatCurrency(stats['totalPendapatanHariIni'] ?? 0),
                      color: Colors.green,
                      icon: Icons.monetization_on,
                      isSmall: true,
                    ),
                    _buildStatCard(
                      title: 'Stok Menipis',
                      value: '${stats['produkMenupis'] ?? 0}',
                      color: Colors.red,
                      icon: Icons.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Monthly Revenue
                _buildMonthlyRevenueCard(stats),
                const SizedBox(height: 24),

                // Sales Chart
                _buildSalesChartCard(chartData),
                const SizedBox(height: 24),

                // Top Products
                if (produkTerlaris.isNotEmpty)
                  _buildTopProductsCard(produkTerlaris),
                const SizedBox(height: 24),

                // Low Stock Products
                if (produkMenupis.isNotEmpty)
                  _buildLowStockCard(produkMenupis),
                const SizedBox(height: 24),

                // Recent Activities
                if (aktivitas.isNotEmpty)
                  _buildRecentActivitiesCard(aktivitas),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGreeting() {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Selamat Pagi';
    } else if (hour < 15) {
      greeting = 'Selamat Siang';
    } else if (hour < 18) {
      greeting = 'Selamat Sore';
    } else {
      greeting = 'Selamat Malam';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          '${widget.user.nama} (${widget.user.role.displayName})',
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
    bool isSmall = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: isSmall ? 14 : 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyRevenueCard(Map<String, dynamic> stats) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pendapatan Bulan Ini',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _formatCurrency(stats['totalPendapatanBulanIni'] ?? 0),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total ${stats['totalTransaksiBulanIni'] ?? 0} transaksi',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesChartCard(List<dynamic> chartData) {
    final spots = <FlSpot>[];
    for (int i = 0; i < chartData.length; i++) {
      final data = chartData[i] as Map<String, dynamic>;
      final total = (data['total'] as num).toDouble();
      spots.add(FlSpot(i.toDouble(), total / 1000));
    }

    if (spots.isEmpty) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.show_chart, size: 40, color: Colors.grey),
                const SizedBox(height: 8),
                const Text('Belum ada data penjualan'),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Grafik Penjualan 7 Hari',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(

                  gridData: const FlGridData(show: false),

                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= chartData.length) {
                            return const Text('');
                          }
                          final data = chartData[idx] as Map<String, dynamic>;
                          return Text(
                            data['tanggal'] as String? ?? '',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            'Rp${(value * 1000).toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                  ),
                    lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 2,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProductsCard(List<dynamic> produkTerlaris) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Produk Terlaris',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: produkTerlaris.length,
              itemBuilder: (context, index) {
                final produk = produkTerlaris[index] as Map<String, dynamic>;
                final nama = produk['nama'] as String? ?? '';
                final terjual = produk['terjual'] as int? ?? 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${index + 1}. $nama',
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '$terjual unit',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockCard(List<dynamic> produkMenupis) {
    return Card(
      elevation: 2,
      color: Colors.red.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning, color: Colors.red),
                const SizedBox(width: 8),
                const Text(
                  'Produk Stok Menipis',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: produkMenupis.length,
              itemBuilder: (context, index) {
                final produk = produkMenupis[index] as Map<String, dynamic>;
                final nama = produk['nama'] as String? ?? '';
                final stok = produk['stok'] as int? ?? 0;
                final stokMinimal = produk['stokMinimal'] as int? ?? 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Stok: $stok (min: $stokMinimal)',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          stok <= 0 ? 'Habis' : 'Pesan',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitiesCard(List<dynamic> aktivitas) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aktivitas Terbaru',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: aktivitas.length,
              itemBuilder: (context, index) {
                final activity = aktivitas[index] as Map<String, dynamic>;
                final nomor = activity['nomorTransaksi'] as String? ?? '';
                final total = activity['total'] as num? ?? 0;
                final tanggal = activity['tanggal'] as DateTime?;
                final status = activity['status'] as String? ?? '';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nomor,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              tanggal != null
                                  ? DateFormat('dd/MM/yyyy HH:mm')
                                      .format(tanggal)
                                  : '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _formatCurrency(total as double? ?? 0),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(dynamic value) {
    if (value is! num) return 'Rp 0';
    final formatter = NumberFormat('#,##0', 'id_ID');
    return 'Rp ${formatter.format(value)}';
  }
}
