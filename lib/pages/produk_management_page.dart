import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../models/produk.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/produk_service.dart';
import '../utils/role_guard.dart';

class ProdukManagementPage extends StatefulWidget {
  const ProdukManagementPage({super.key});

  @override
  State<ProdukManagementPage> createState() => _ProdukManagementPageState();
}


class _ProdukManagementPageState extends State<ProdukManagementPage> {
  final produkService = ProdukService();
  late Future<List<Produk>> _produkFuture;

  bool _hasRoleAccess = false;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    final canAccess = await RoleGuard.ensureRole(
      context: context,
      requiredRole: UserRole.admin,
    );

    if (!mounted) return;

    setState(() {
      _hasRoleAccess = canAccess;
    });

    if (canAccess) {
      _loadProduk();
    }
  }

  void _loadProduk() {
    _produkFuture = produkService.getProduk();
  }


  @override
  Widget build(BuildContext context) {
    if (!_hasRoleAccess) {
      // While redirecting, show a neutral placeholder.
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(

      appBar: AppBar(
        title: const Text('Manajemen Produk'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProdukDialog(context),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(_loadProduk);
        },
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
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _showProdukDialog(context),
                      child: const Text('Tambah Produk Pertama'),
                    ),
                  ],
                ),
              );
            }

            final produks = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: produks.length,
              itemBuilder: (context, index) {
                final produk = produks[index];
                return _buildProdukCard(context, produk);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildProdukCard(BuildContext context, Produk produk) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        produk.nama,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        produk.kategori,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Text('Edit'),
                      onTap: () => _showProdukDialog(context, produk),
                    ),
                    PopupMenuItem(
                      child: const Text('Hapus'),
                      onTap: () => _deleteProduk(produk.id),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Harga',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      _formatCurrency(produk.harga),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stok',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '${produk.stok} unit',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: produk.stokMenupis
                                ? Colors.red
                                : Colors.black,
                          ),
                        ),
                        if (produk.stokMenupis)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(Icons.warning, color: Colors.red, size: 16),
                          ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Min. Stok',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      '${produk.stokMinimal} unit',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _updateStok(
                    context,
                    produk,
                    produk.stok + 1,
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Stok +'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: produk.stok > 0
                      ? () => _updateStok(
                            context,
                            produk,
                            produk.stok - 1,
                          )
                      : null,
                  icon: const Icon(Icons.remove, size: 18),
                  label: const Text('Stok -'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showProdukDialog(BuildContext context, [Produk? produk]) {
    final namaController = TextEditingController(text: produk?.nama ?? '');
    final hargaController =
        TextEditingController(text: produk?.harga.toString() ?? '');
    final stokController =
        TextEditingController(text: produk?.stok.toString() ?? '');
    final stokMinimalController =
        TextEditingController(text: produk?.stokMinimal.toString() ?? '');
    final kategoriController =
        TextEditingController(text: produk?.kategori ?? '');
    final deskripsiController =
        TextEditingController(text: produk?.deskripsi ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(produk == null ? 'Tambah Produk' : 'Edit Produk'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Produk',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hargaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  border: OutlineInputBorder(),
                  prefixText: 'Rp ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stokController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stokMinimalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok Minimal',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: kategoriController,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deskripsiController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (namaController.text.isEmpty ||
                  hargaController.text.isEmpty ||
                  stokController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Isi semua data')),
                );
                return;
              }

              try {
                final newProduk = Produk(
                  id: produk?.id ?? const Uuid().v4(),
                  nama: namaController.text,
                  harga: double.parse(hargaController.text),
                  stok: int.parse(stokController.text),
                  stokMinimal: int.parse(stokMinimalController.text),
                  kategori: kategoriController.text,
                  deskripsi: deskripsiController.text.isEmpty
                      ? null
                      : deskripsiController.text,
                  dibuat: produk?.dibuat,
                  diperbarui: DateTime.now(),
                );

                if (produk == null) {
                  await produkService.tambahProduk(newProduk);
                } else {
                  await produkService.updateProduk(newProduk);
                }

                if (mounted) {
                  Navigator.pop(context);
                  setState(_loadProduk);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        produk == null
                            ? 'Produk ditambahkan'
                            : 'Produk diperbarui',
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: Text(produk == null ? 'Tambah' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _updateStok(BuildContext context, Produk produk, int newStok) async {
    try {
      await produkService.updateStok(produk.id, newStok);
      if (mounted) {
        setState(_loadProduk);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stok diperbarui')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _deleteProduk(String id) async {
    try {
      await produkService.hapusProduk(id);
      if (mounted) {
        setState(_loadProduk);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk dihapus')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  String _formatCurrency(double value) {
    final formatter = NumberFormat('#,##0', 'id_ID');
    return 'Rp ${formatter.format(value)}';
  }
}

