# 🎯 Fitur-Fitur Baru Aplikasi Toko Bahan Makanan

Aplikasi telah ditingkatkan dengan fitur-fitur yang lebih variatif dan modern untuk pengalaman pengguna yang lebih baik!

## 📋 Daftar Fitur Utama

### 1. 🏠 **Halaman Beranda (Home Page)**
**Lokasi**: `lib/pages/home_page.dart`

#### Fitur:
- **Greeting Section**: Sambutan personal kepada pengguna dengan nama mereka
- **Pilih Barang**: Dropdown menu dengan 10 jenis barang yang tersedia
  - Beras Premium 5kg - Rp 85.000
  - Minyak Goreng 2L - Rp 28.000
  - Tepung Terigu 1kg - Rp 8.000
  - Telur Ayam 1kg - Rp 32.000
  - Gula Putih 1kg - Rp 12.000
  - Garam Halus 500g - Rp 5.000
  - Mentega 500g - Rp 45.000
  - Susu Cair 1L - Rp 22.000
  - Keju Parut 250g - Rp 35.000
  - Bawang Putih 500g - Rp 15.000

- **Input Jumlah**: TextField untuk memasukkan jumlah barang
- **Keranjang Belanja**: Menampilkan daftar item yang dipilih dengan:
  - Nama barang
  - Jumlah dan harga per unit
  - Subtotal per item
  - Tombol hapus untuk setiap item
- **Total Belanja**: Menampilkan total belanja dalam kartu hijau
- **Aksi**: 
  - Tombol "Lihat Struk" untuk melihat detail pembelian
  - Tombol "Reset" untuk menghapus semua item dari keranjang

---

### 2. 👤 **Halaman Profil (Profile Page)**
**Lokasi**: `lib/pages/profile_page.dart`

#### Fitur:
- **Avatar Profil**: Menampilkan inisial nama pengguna dalam lingkaran hijau
- **Mode Edit**: Tombol edit di bagian atas AppBar
  - Klik untuk memasuki mode edit
  - Klik centang untuk menyimpan perubahan

- **Form Profil yang Dapat Diedit**:
  - ✏️ **Nama Lengkap**: Dengan ikon orang
  - ✏️ **Email**: Dengan ikon email
  - ✏️ **No. Telepon**: Dengan ikon telepon
  - ✏️ **Alamat**: Dengan ikon lokasi (multi-line)

- **Informasi Tambahan**:
  - **Anggota Sejak**: Tanggal pendaftaran pengguna
  - **Statistik Akun**:
    - Total Transaksi (12)
    - Poin Loyalitas (450)

- **Validasi Data**: Semua field harus diisi sebelum menyimpan
- **Feedback**: Snackbar konfirmasi ketika data berhasil diperbarui

---

### 3. 📊 **Halaman Riwayat Transaksi (History Page)**
**Lokasi**: `lib/pages/history_page.dart`

#### Fitur:
- **Kartu Ringkasan (Summary Cards)**:
  - Total Transaksi
  - Total Belanja

- **Filter Transaksi**:
  - Semua (default)
  - Selesai
  - Pending

- **Daftar Transaksi Terbaru**:
  - Nomor transaksi
  - Tanggal dan waktu pembelian
  - Jumlah item
  - Total belanja
  - Status transaksi (Selesai/Pending) dengan warna berbeda
    - Hijau untuk Selesai
    - Oranye untuk Pending

- **Sample Data**: 4 transaksi contoh untuk demonstrasi

---

### 4. ⚙️ **Halaman Pengaturan (Settings Page)**
**Lokasi**: `lib/pages/settings_page.dart`

#### Fitur:
**Bagian Notifikasi:**
- Toggle untuk Notifikasi Pesanan
- Toggle untuk Notifikasi Promosi

**Bagian Tampilan:**
- Toggle untuk Mode Gelap (Dark Mode)

**Bagian Preferensi:**
- Dropdown untuk memilih Bahasa (Indonesia, English, Melayu)
- Dropdown untuk memilih Mata Uang (IDR, USD, SGD)

**Bagian Keamanan & Privasi:**
- Ubah Kata Sandi (dengan dialog form)
- Privasi Akun
- Riwayat Aktivitas

**Bagian Tentang:**
- Tentang Aplikasi (menampilkan informasi versi)
- Kebijakan Privasi
- Syarat & Ketentuan
- Versi Aplikasi (1.0.0)

**Tombol Keluar (Logout):**
- Tombol merah dengan ikon logout
- Konfirmasi sebelum keluar dari aplikasi

---

### 5. 🧭 **Navigasi Bottom Bar**
**Lokasi**: `lib/main.dart` - MainNavigationPage

#### Fitur:
Bottom Navigation Bar dengan 4 menu utama:
1. **Beranda** (Home icon) - Belanja barang
2. **Riwayat** (History icon) - Melihat riwayat transaksi
3. **Profil** (Person icon) - Edit data profil
4. **Pengaturan** (Settings icon) - Konfigurasi aplikasi

---

## 📁 Struktur File Baru

```
lib/
├── main.dart                          (Updated - Main entry point dengan navigation)
├── models/
│   ├── barang.dart                   (Existing)
│   ├── item_transaksi.dart          (Existing)
│   ├── transaksi.dart               (Existing)
│   └── user.dart                    ✨ NEW - Model User/Profil
└── pages/                            ✨ NEW - Direktori halaman-halaman
    ├── home_page.dart              ✨ NEW - Halaman berbelanja utama
    ├── profile_page.dart           ✨ NEW - Halaman profil dengan edit
    ├── history_page.dart           ✨ NEW - Halaman riwayat transaksi
    └── settings_page.dart          ✨ NEW - Halaman pengaturan
```

---

## 🎨 Model Data Baru

### User Model (`lib/models/user.dart`)
```dart
class User {
  String nama;                    // Nama lengkap
  String email;                   // Email pengguna
  String noTelepon;              // Nomor telepon
  String alamat;                 // Alamat lengkap
  String? profileImage;          // Foto profil (optional)
  final DateTime terdaftar;      // Tanggal pendaftaran
}
```

---

## 🚀 Cara Menggunakan Fitur Baru

### Berbelanja
1. Buka aplikasi → tab **Beranda**
2. Pilih barang dari dropdown
3. Masukkan jumlah yang diinginkan
4. Klik **"Tambah ke Keranjang"**
5. Ulangi untuk barang lainnya
6. Lihat total belanja di bawah
7. Klik **"Lihat Struk"** untuk detail atau **"Reset"** untuk membersihkan keranjang

### Edit Profil
1. Buka aplikasi → tab **Profil**
2. Klik tombol **Edit** (ikon pensil di AppBar)
3. Ubah informasi yang diinginkan
4. Klik tombol **Centang** untuk menyimpan perubahan
5. Akan muncul notifikasi konfirmasi

### Lihat Riwayat Transaksi
1. Buka aplikasi → tab **Riwayat**
2. Lihat ringkasan total transaksi dan belanja
3. Gunakan filter untuk memilih kategori transaksi
4. Klik pada transaksi untuk melihat detail (fitur ini dapat dikembangkan lebih lanjut)

### Pengaturan Aplikasi
1. Buka aplikasi → tab **Pengaturan**
2. Aktifkan/nonaktifkan notifikasi
3. Pilih preferensi bahasa dan mata uang
4. Kelola keamanan akun
5. Klik **"Keluar"** untuk logout

---

## ✨ Keunggulan Fitur Baru

✅ **Lebih Variatif**: Berbagai halaman dengan fungsi berbeda
✅ **Profil Dapat Diedit**: User bisa mengupdate informasi pribadi mereka
✅ **Navigation Intuitif**: Bottom bar untuk akses mudah ke semua fitur
✅ **UI Modern**: Desain Material Design 3 dengan warna tema hijau
✅ **User Experience**: Snackbar feedback, validasi input, dan dialog confirmasi
✅ **Responsive Design**: Tampilan menyesuaikan dengan ukuran layar

---

## 🔧 Pengembangan Lebih Lanjut

Fitur-fitur yang dapat ditambahkan di masa depan:
- Simpan data user ke local storage (SharedPreferences/SQLite)
- Simpan riwayat transaksi
- Sistem kategori produk yang lebih lengkap
- Promo dan diskon
- Payment gateway integration
- Real-time notifications
- Wishlist/Favorit
- Rating dan review produk
- Admin dashboard
- API integration untuk backend

---

## 📝 Catatan Versi

**Versi 1.0.0**
- Fitur dasar berbelanja
- Manajemen profil pengguna
- Riwayat transaksi
- Pengaturan aplikasi
- Navigasi bottom bar

---

*Aplikasi Toko Bahan Makanan - Made with ❤️ using Flutter*
