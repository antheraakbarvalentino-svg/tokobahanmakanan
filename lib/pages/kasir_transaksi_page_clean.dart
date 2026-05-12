import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/barang.dart';
import '../models/item_transaksi.dart';
import '../models/transaksi.dart';
import '../models/user.dart';
import '../utils/animations.dart';

class KasirTransaksiPage extends StatefulWidget {
  final User user;

  const KasirTransaksiPage({super.key, required this.user});

  @override
  State<KasirTransaksiPage> createState() => _KasirTransaksiPageState();
}

class _KasirTransaksiPageState extends State<KasirTransaksiPage> {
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
        title: const Text('STRUK PEMBELIAN'),
        content: SingleChildScrollView(
          child: Text(transaksi.generateStruk()),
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

  void _selesaiTransaksi() {
    if (transaksi.items.isEmpty) {
      _showSnackBar('Keranjang masih kosong');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Transaksi'),
        content: Text(
          'Total: Rp ${transaksi.hitungTotal().toStringAsFixed(0)}\n\n'
          'Selesaikan transaksi ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('Transaksi selesai!');
              _resetTransaksi();
            },
            child: const Text('Selesai'),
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
        title: const Text('Proses Transaksi'),
      ),
      body: Row(
        children: [
          // Left Side - Product Selection
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pilih Barang',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButton<int>(
                        isExpanded: true,
                        value: _selectedBarangIndex,
                        items: List.generate(
                          dataBarang.length,
                          (index) => DropdownMenuItem(
                            value: index,
                            child: Text(dataBarang[index].nama),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedBarangIndex = value ?? 0;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Harga: Rp ${dataBarang[_selectedBarangIndex].harga.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _jumlahController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Masukkan jumlah',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah ke Keranjang'),
                          onPressed: _tambahBarang,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Right Side - Cart
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: const Text(
                    'Keranjang Belanja',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: transaksi.items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: 64,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Keranjang kosong',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: transaksi.items.length,
                          itemBuilder: (context, index) {
                            final item = transaksi.items[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                                vertical: 4.0,
                              ),
                              child: Card(
                                child: ListTile(
                                  title: Text(item.barang.nama),
                                  subtitle: Text(
                                    '${item.jumlah} x Rp ${item.barang.harga.toStringAsFixed(0)} = '
                                    'Rp ${item.subtotal.toStringAsFixed(0)}',
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _hapusItem(index),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Rp ${transaksi.hitungTotal().toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.receipt),
                              label: const Text('Struk'),
                              onPressed: _lihatStruk,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.check_circle),
                              label: const Text('Selesai'),
                              onPressed: _selesaiTransaksi,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reset'),
                              onPressed: _resetTransaksi,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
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
          ),
        ],
      ),
    );
  }
}
