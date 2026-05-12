import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/barang.dart';
import '../models/item_transaksi.dart';
import '../models/transaksi.dart';
import '../models/user.dart';
import '../utils/animations.dart';

class HomePage extends StatefulWidget {
  final User user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late List<Barang> dataBarang;
  late Transaksi transaksi;
  final TextEditingController _jumlahController = TextEditingController();
  int _selectedBarangIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    dataBarang = [
      Barang(nama: 'Beras Premium 5kg', harga: 85000),
      Barang(nama: 'Minyak Goreng 2L', harga: 28000),
      Barang(nama: 'Tepung Terigu 1kg', harga: 8000),
      Barang(nama: 'Telur Ayam 1kg', harga: 32000),
      Barang(nama: 'Gula Putih 1kg', harga: 12000),
      Barang(nama: 'Garam Halus 500g', harga: 5000),
      Barang(nama: 'Mentega 500g', harga: 45000),
      Barang(nama: 'Susu Cair 1L', harga: 22000),
      Barang(nama: 'Keju Parut 250g', harga: 35000),
      Barang(nama: 'Bawang Putih 500g', harga: 15000),
    ];

    transaksi = Transaksi(
      id: const Uuid().v4(),
      items: [],
      nomorTransaksi: 'TRX${DateTime.now().millisecondsSinceEpoch}',
      status: StatusTransaksi.pending,
    );
  }

  void _tambahBarang() {
    if (_jumlahController.text.isEmpty) {
      _showSnackBar('Masukkan jumlah terlebih dahulu');
      return;
    }

    try {
      final jumlah = int.parse(_jumlahController.text);
      if (jumlah <= 0) {
        _showSnackBar('Jumlah harus lebih dari 0');
        return;
      }

      final barang = dataBarang[_selectedBarangIndex];
      final itemTransaksi = ItemTransaksi(barang: barang, jumlah: jumlah);

      setState(() {
        transaksi.tambahItem(itemTransaksi);
        _jumlahController.clear();
      });

      _showSnackBar('${barang.nama} ditambahkan ke keranjang');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  void _hapusItem(int index) {
    setState(() {
      transaksi.hapusItem(index);
    });
    _showSnackBar('Item dihapus');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _lihatStruk() {
    if (transaksi.items.isEmpty) {
      _showSnackBar('Keranjang masih kosong');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Struk Pembelian'),
        content: SingleChildScrollView(
          child: Text(
            transaksi.generateStruk(),
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _resetTransaksi() {
    setState(() {
      _initializeData();
    });
    _showSnackBar('Transaksi direset');
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Toko Bahan Makanan'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting Section
              FadeInAnimation(
                duration: const Duration(milliseconds: 800),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade400, Colors.green.shade600],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang, ${widget.user.nama}! 👋',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Belanja kebutuhan dapur Anda dengan mudah',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Pilih Barang Section
              SlideInAnimation(
                direction: SlideDirection.fromLeft,
                duration: const Duration(milliseconds: 700),
                child: const Text(
                  'Pilih Barang',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButton<int>(
                value: _selectedBarangIndex,
                isExpanded: true,
                items: List.generate(
                  dataBarang.length,
                  (index) => DropdownMenuItem(
                    value: index,
                    child: Text(
                      '${dataBarang[index].nama} - Rp ${dataBarang[index].harga.toStringAsFixed(0)}',
                    ),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedBarangIndex = value ?? 0;
                  });
                },
              ),
              const SizedBox(height: 12),

              // Input Jumlah
              TextField(
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Jumlah',
                  hintText: 'Masukkan jumlah barang',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Button Tambah
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Tambah ke Keranjang'),
                  onPressed: _tambahBarang,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Keranjang Section
              const Text(
                'Keranjang Belanja',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (transaksi.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'Keranjang masih kosong',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: transaksi.items.length,
                  itemBuilder: (context, index) {
                    final item = transaksi.items[index];
                    return BounceAnimation(
                      index: index,
                      delayBetweenItems: const Duration(milliseconds: 50),
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(item.barang.nama),
                          subtitle: Text(
                            '${item.jumlah} x Rp ${item.barang.harga.toStringAsFixed(0)}',
                          ),
                          trailing: SizedBox(
                            width: 100,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  'Rp ${item.subtotal.toStringAsFixed(0)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _hapusItem(index),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 16),

              // Total Section
              if (transaksi.items.isNotEmpty)
                ScaleAnimation(
                  duration: const Duration(milliseconds: 600),
                  child: Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Rp ${transaksi.hitungTotalAkhir().toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Action Buttons
              if (transaksi.items.isNotEmpty)
                FadeInAnimation(
                  delay: 0.5,
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.receipt),
                          label: const Text('Lihat Struk'),
                          onPressed: _lihatStruk,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                          onPressed: _resetTransaksi,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
