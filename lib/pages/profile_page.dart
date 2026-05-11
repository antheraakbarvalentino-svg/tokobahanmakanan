import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/animations.dart';

class ProfilePage extends StatefulWidget {
  final User user;
  final Function(User) onUserChanged;

  const ProfilePage({
    super.key,
    required this.user,
    required this.onUserChanged,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _namaController;
  late TextEditingController _emailController;
  late TextEditingController _noTeleponController;
  late TextEditingController _alamatController;
  bool _isEditMode = false;
  File? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();
  final authService = AuthService();

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.user.nama);
    _emailController = TextEditingController(text: widget.user.email);
    _noTeleponController = TextEditingController(text: widget.user.noTelepon);
    _alamatController = TextEditingController(text: widget.user.alamat);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _noTeleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  void _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      _showSnackBar('Error picking image: $e');
    }
  }

  void _toggleEditMode() {
    if (_isEditMode) {
      // Save changes
      if (_namaController.text.isEmpty ||
          _emailController.text.isEmpty ||
          _noTeleponController.text.isEmpty ||
          _alamatController.text.isEmpty) {
        _showSnackBar('Semua field harus diisi');
        return;
      }

      try {
        final updatedUser = widget.user.copyWith(
          nama: _namaController.text,
          email: _emailController.text,
          noTelepon: _noTeleponController.text,
          alamat: _alamatController.text,
          profileImagePath: _selectedImage?.path ?? widget.user.profileImagePath,
        );

        authService.updateUser(updatedUser).then((result) {
          if (result['success']) {
            widget.onUserChanged(updatedUser);
            _showSnackBar('Profil berhasil diperbarui');
          } else {
            _showSnackBar('Error: ${result['message']}');
          }
        });
      } catch (e) {
        _showSnackBar('Error: $e');
        return;
      }
    }

    setState(() {
      _isEditMode = !_isEditMode;
      if (!_isEditMode) {
        _selectedImage = null;
      }
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              authService.logout().then((_) {
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Profil Pengguna'),
        actions: [
          IconButton(
            icon: Icon(_isEditMode ? Icons.check : Icons.edit),
            onPressed: _toggleEditMode,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Avatar
              ScaleAnimation(
                duration: const Duration(milliseconds: 800),
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.green.shade100,
                        border: Border.all(
                          color: Colors.green,
                          width: 3,
                        ),
                      ),
                      child: _selectedImage != null
                          ? ClipOval(
                              child: Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : widget.user.profileImagePath != null
                              ? ClipOval(
                                  child: Image.file(
                                    File(widget.user.profileImagePath!),
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    widget.user.nama.isNotEmpty
                                        ? widget.user.nama[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                    ),
                    if (_isEditMode)
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, color: Colors.white),
                          onPressed: _pickImage,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Edit Mode Info
              if (_isEditMode)
                FadeInAnimation(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.blue.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Mode edit diaktifkan. Tekan centang untuk menyimpan perubahan.',
                            style: TextStyle(color: Colors.blue.shade700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_isEditMode) const SizedBox(height: 24),

              // Form Fields
              SlideInAnimation(
                direction: SlideDirection.fromLeft,
                duration: const Duration(milliseconds: 700),
                child: _buildTextField(
                  controller: _namaController,
                  label: 'Nama Lengkap',
                  icon: Icons.person,
                  enabled: _isEditMode,
                ),
              ),
              const SizedBox(height: 16),

              SlideInAnimation(
                direction: SlideDirection.fromLeft,
                duration: const Duration(milliseconds: 700),
                child: _buildTextField(
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email,
                  enabled: false, // Email tidak bisa diubah
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              const SizedBox(height: 16),

              SlideInAnimation(
                direction: SlideDirection.fromLeft,
                duration: const Duration(milliseconds: 700),
                child: _buildTextField(
                  controller: _noTeleponController,
                  label: 'No. Telepon',
                  icon: Icons.phone,
                  enabled: _isEditMode,
                  keyboardType: TextInputType.phone,
                ),
              ),
              const SizedBox(height: 16),

              SlideInAnimation(
                direction: SlideDirection.fromLeft,
                duration: const Duration(milliseconds: 700),
                child: _buildTextField(
                  controller: _alamatController,
                  label: 'Alamat',
                  icon: Icons.location_on,
                  enabled: _isEditMode,
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 24),

              // Member Since Section
              FadeInAnimation(
                delay: 0.4,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Anggota Sejak',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatDate(widget.user.terdaftar),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Account Stats
              Row(
                children: [
                  Expanded(
                    child: ScaleAnimation(
                      duration: const Duration(milliseconds: 600),
                      child: _buildStatCard(
                        title: 'Transaksi',
                        value: '12',
                        icon: Icons.shopping_cart,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ScaleAnimation(
                      duration: const Duration(milliseconds: 600),
                      child: _buildStatCard(
                        title: 'Poin',
                        value: '450',
                        icon: Icons.star,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Logout Button
              FadeInAnimation(
                delay: 0.6,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                  onPressed: _logout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool enabled,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: !enabled,
        fillColor: !enabled ? Colors.grey.shade100 : Colors.transparent,
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.green),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
