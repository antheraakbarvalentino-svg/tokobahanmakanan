import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/barang.dart';
import '../utils/animations.dart';

/// Versi sederhana & utuh untuk menghindari file yang sebelumnya terpotong.
/// Fokus: UI manajemen produk berbasis model `Barang` (lokal).
class ProdukManagementPage extends StatefulWidget {
  const ProdukManagementPage({super.key});

  @override
  State<ProdukManagementPage> createState() => _ProdukManagementPageState();
}

class _ProdukManagementPageState extends State<ProdukManagementPage> {
  final List<Barang> _produkList = [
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

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();

  void _addProduct() {
    _namaController.clear();
    _hargaController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Produk Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Produk',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hargaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              final nama = _namaController.text.trim();
              final hargaText = _hargaController.text.trim();

              if (nama.isEmpty || hargaText.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Semua field harus diisi')),
                );
                return;
              }

              final harga = double.tryParse(hargaText);
              if (harga == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Harga tidak valid')),
                );
                return;
              }

              setState(() {
                _produkList.add(Barang(nama: nama, harga: harga));
              });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Produk berhasil ditambahkan')),
              );
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  void _editProduct(int index) {
    _namaController.text = _produkList[index].nama;
    _hargaController.text = _produkList[index].harga.toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Produk'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Produk',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hargaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              final nama = _namaController.text.trim();
              final hargaText = _hargaController.text.trim();

              if (nama.isEmpty || hargaText.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Semua field harus diisi')),
                );
                return;
              }

              final harga = double.tryParse(hargaText);
              if (harga == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Harga tidak valid')),
                );
                return;
              }

              setState(() {
                _produkList[index] = Barang(nama: nama, harga: harga);
              });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Produk berhasil diperbarui')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _deleteProduct(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: const Text('Apakah Anda yakin ingin menghapus produk ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _produkList.removeAt(index);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Produk berhasil dihapus')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Manajemen Produk'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: FadeAnimation(
              duration: const Duration(milliseconds: 600),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Produk',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_produkList.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.inventory_2,
                      size: 48,
                      color: Colors.blue,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _produkList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Tidak ada produk',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _produkList.length,
                    itemBuilder: (context, index) {
                      final produk = _produkList[index];
                      return ScaleAnimation(
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.shopping_bag,
                                color: Colors.green.shade400,
                              ),
                            ),
                            title: Text(produk.nama),
                            subtitle: Text(
                              'Rp ${produk.harga.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: Colors.green.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: PopupMenuButton<int>(
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 1,
                                  child: const Text('Edit'),
                                  onTap: () => _editProduct(index),
                                ),
                                PopupMenuItem(
                                  value: 2,
                                  child: const Text('Hapus'),
                                  onTap: () => _deleteProduct(index),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProduct,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
    );
  }
}

