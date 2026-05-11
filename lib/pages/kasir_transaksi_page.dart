import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/barang.dart';
import '../models/item_transaksi.dart';
import '../models/produk.dart';
import '../models/transaksi.dart';
import '../services/produk_service.dart';
import '../services/transaksi_service.dart';

class KasirTransaksiPage extends StatefulWidget {
  const KasirTransaksiPage({super.key});

  @override
  State<KasirTransaksiPage> createState() => _KasirTransaksiPageState();
}

class _KasirTransaksiPageState extends State<KasirTransaksiPage> {
  final produkService = ProdukService();
  final transaksiService = TransaksiService();
  late Future<List<Produk>> _produkFuture;

  final List<ItemTransaksi> _keranjang = [];
  double _diskon = 0;
  double _pajak = 0;
  final TextEditingController _diskonController = TextEditingController();
  final TextEditingController _pajakController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProduk();
  }

  void _loadProduk() {
    _produkFuture = produkService.getProduk();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir - Transaksi'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Row(
        children: [
          // Product List
          Expanded(
            flex: 2,
            child: FutureBuilder<List<Produk>>(
              future: _produkFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory, size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('Belum ada produk'),
                      ],
                    ),
                  );
                }

                var produks = snapshot.data!;
                
                // Filter berdasarkan pencarian
                if (_searchController.text.isNotEmpty) {
                  produks = produks
                      .where((p) => p.nama
                          .toLowerCase()
                          .contains(_searchController.text.toLowerCase()))
                      .toList();
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Cari produk...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                        onChanged: (value) => setState(() {}),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: produks.length,
                        itemBuilder: (context, index) {
                          final produk = produks[index];
                          return _buildProdukItem(produk);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // Cart Section
          Expanded(
            flex: 1,
            child: _buildCartSection(),
          ),
        ],
      ),
    );
  }

  Widget _buildProdukItem(Produk produk) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              produk.nama,
              style: const TextStyle(fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatCurrency(produk.harga),
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Stok: ${produk.stok}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: produk.stok > 0
                      ? () => _tambahKeKeranjang(produk)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                  child: const Text(
                    'Tambah',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartSection() {
    return Container(
      color: Colors.grey[100],
      child: Column(
        children: [
          // Header
          Container(
            color: Colors.orange,
            padding: const EdgeInsets.all(12),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Keranjang',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.shopping_cart, color: Colors.orange),
                ),
              ],
            ),
          ),

          // Cart Items
          Expanded(
            child: _keranjang.isEmpty
                ? const Center(
                    child: Text('Keranjang kosong'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _keranjang.length,
                    itemBuilder: (context, index) {
                      final item = _keranjang[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.barang.nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _keranjang.removeAt(index);
                                      });
                                    },
                                    icon: const Icon(Icons.close,
                                        color: Colors.red, size: 18),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${item.jumlah} x ${_formatCurrency(item.barang.harga)}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    _formatCurrency(item.subtotal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Totals
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
              color: Colors.white,
            ),
            child: Column(
              children: [
                // Diskon
                Row(
                  children: [
                    const Text('Diskon:'),
                    const Spacer(),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: _diskonController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _diskon = double.tryParse(value) ?? 0;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Pajak
                Row(
                  children: [
                    const Text('Pajak:'),
                    const Spacer(),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: _pajakController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _pajak = double.tryParse(value) ?? 0;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      _formatCurrency(_hitungTotal()),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _keranjang.isEmpty ? null : _prosesTransaksi,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text(
                          'Bayar',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _keranjang.isEmpty
                            ? null
                            : () {
                                setState(() {
                                  _keranjang.clear();
                                  _diskon = 0;
                                  _pajak = 0;
                                  _diskonController.clear();
                                  _pajakController.clear();
                                });
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _tambahKeKeranjang(Produk produk) {
    final barang = Barang(nama: produk.nama, harga: produk.harga);
    
    try {
      final existingIndex = _keranjang
          .indexWhere((item) => item.barang.nama == barang.nama);

      if (existingIndex != -1) {
        final existing = _keranjang[existingIndex];
        setState(() {
          _keranjang[existingIndex] =
              ItemTransaksi(barang: barang, jumlah: existing.jumlah + 1);
        });
      } else {
        setState(() {
          _keranjang.add(ItemTransaksi(barang: barang, jumlah: 1));
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  double _hitungTotal() {
    double subtotal = _keranjang.fold(0, (sum, item) => sum + item.subtotal);
    double total = subtotal - _diskon + _pajak;
    return total < 0 ? 0 : total;
  }

  void _prosesTransaksi() async {
    if (_keranjang.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang masih kosong')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Proses Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Pembeli (Opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final transaksi = Transaksi(
                  id: const Uuid().v4(),
                  items: List.from(_keranjang),
                  nomorTransaksi: transaksiService.generateNomorTransaksi(),
                  namaPembeli:
                      _namaController.text.isEmpty ? null : _namaController.text,
                  diskon: _diskon > 0 ? _diskon : null,
                  pajak: _pajak > 0 ? _pajak : null,
                );

                await transaksiService.tambahTransaksi(transaksi);

                // Update stok (lookup aman by nama, lalu kurangi stok pakai id)
                for (var item in _keranjang) {
                  final produks = await produkService.getProduk();
                  final produk = produks
                      .where((p) => p.nama == item.barang.nama)
                      .toList();

                  if (produk.isEmpty) continue;

                  await produkService.kurangiStok(produk.first.id, item.jumlah);
                }

                if (!mounted) return;

                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Struk Pembelian'),
                    content: SingleChildScrollView(
                      child: Text(transaksi.generateStruk()),
                    ),
                    actions: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() {
                            _keranjang.clear();
                            _diskon = 0;
                            _pajak = 0;
                            _diskonController.clear();
                            _pajakController.clear();
                            _namaController.clear();
                            _loadProduk();
                          });
                        },
                        child: const Text('Selesai'),
                      ),
                    ],
                  ),
                );
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Proses'),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double value) {
    final formatter = NumberFormat('#,##0', 'id_ID');
    return 'Rp ${formatter.format(value)}';
  }

  @override
  void dispose() {
    _diskonController.dispose();
    _pajakController.dispose();
    _namaController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
