# CONTOH OUTPUT APLIKASI

## 📱 Tampilan UI Aplikasi

Aplikasi menampilkan interface yang user-friendly dengan bagian-bagian berikut:

### 1. **Header: Toko Bahan Makanan**
   - AppBar berwarna hijau dengan judul aplikasi

### 2. **Section: Pilih Barang**
   - Dropdown berisi daftar barang dengan harga
   - Contoh: "Beras 5kg - Rp 75000"

### 3. **Input Jumlah**
   - TextField untuk memasukkan jumlah barang
   - Validasi: hanya angka positif

### 4. **Tombol Aksi**
   - "Tambah ke Keranjang" - menambahkan ke transaksi
   - "Lihat Struk" - membuka dialog struk
   - "Reset" - mengatur ulang transaksi

### 5. **Keranjang Belanja**
   - List item yang sudah ditambahkan
   - Setiap item menunjukkan: nama, qty, harga satuan, subtotal, tombol delete

### 6. **Total Belanja**
   - Container dengan highlight hijau
   - Menampilkan total belanja keseluruhan

---

## 🧾 Contoh Output STRUK

### Skenario: Pembelian 3 Jenis Barang

Ketika user menambahkan:
- Beras 5kg (harga 75.000) × 2 item
- Minyak Goreng 2L (harga 28.000) × 1 item  
- Telur Ayam 1kg (harga 32.000) × 3 item

Output Struk akan menampilkan:

```
═══════════════════════════════════
     TOKO BAHAN MAKANAN
═══════════════════════════════════

Nomor Transaksi: TRX-2024-001
Tanggal: 04/05/2024 14:35

───────────────────────────────────
Barang              Qty    Harga
───────────────────────────────────
Beras 5kg            2x    Rp 150000
Minyak Goreng 2L     1x     Rp 28000
Telur Ayam 1kg       3x     Rp 96000
───────────────────────────────────
TOTAL                           Rp 274000
═══════════════════════════════════
Terima Kasih atas Pembelian Anda
═══════════════════════════════════
```

---

## ✨ Fitur-Fitur Utama

### Menambahkan Barang ke Keranjang

```
1. Pilih barang dari dropdown
2. Masukkan jumlah (contoh: 5)
3. Klik "Tambah ke Keranjang"
   → Barang ditambahkan ke list keranjang
   → Snackbar menampilkan notifikasi sukses
   → Total otomatis diperbarui
```

### Menghapus Item dari Keranjang

```
1. Di setiap item di keranjang, ada tombol delete (ikon tempat sampah)
2. Klik tombol delete
   → Item dihapus dari keranjang
   → Total otomatis dihitung ulang
   → Snackbar menampilkan notifikasi
```

### Melihat Struk Pembelian

```
1. Klik tombol "Lihat Struk"
   → Dialog popup menampilkan struk lengkap
   → Format monospace untuk alignment yang baik
   → Menampilkan nomor transaksi, tanggal, detail item, total
2. Klik "Tutup" untuk menutup dialog
```

### Reset Transaksi

```
1. Klik tombol "Reset"
   → Keranjang dikosongkan
   → Nomor transaksi diperbarui dengan timestamp baru
   → Semua field input direset
```

---

## 🔢 Contoh Perhitungan Total

### Contoh 1: Pembelian Sederhana
```
Item: Beras 5kg × 2
Harga: 75.000 × 2 = 150.000
Total: 150.000 ✓
```

### Contoh 2: Multiple Items
```
Item 1: Beras 5kg × 2 = 150.000
Item 2: Minyak Goreng 2L × 1 = 28.000
Item 3: Telur Ayam 1kg × 3 = 96.000
───────────────────────────
Total: 150.000 + 28.000 + 96.000 = 274.000 ✓
```

### Contoh 3: Hapus dan Recount
```
Keranjang awal: 
- Item A = 100.000
- Item B = 50.000
- Item C = 30.000
Total awal = 180.000

Setelah hapus Item B:
- Item A = 100.000
- Item C = 30.000
Total baru = 130.000 ✓
```

---

## 📊 Validasi Data

### ✅ Yang BOLEH:
- Nama barang: "Beras 5kg" (tidak kosong)
- Harga: 75000 (positif)
- Harga: 0 (free item boleh)
- Jumlah: 1, 2, 3, ... (positif)

### ❌ Yang TIDAK BOLEH:
- Nama barang: "" (kosong) → ArgumentError
- Harga: -5000 (negatif) → ArgumentError
- Jumlah: 0 atau -1 (non-positif) → ArgumentError
- Nomor transaksi: "" (kosong) → ArgumentError

---

## 🎯 User Flow Diagram

```
START
  ↓
APLIKASI BUKA
  ↓
PILIH BARANG (Dropdown) → MASUKKAN JUMLAH → KLIK TAMBAH
  ↓
ITEM DITAMBAH KE KERANJANG
  ↓
[OPSI 1] TAMBAH ITEM LAGI?
  ↓ YA
REPEAT dari PILIH BARANG
  ↓ TIDAK
[OPSI 2] LIHAT STRUK?
  ↓ YA
TAMPILKAN DIALOG STRUK
  ↓
KLIK TUTUP → KEMBALI KE MAIN
  ↓ TIDAK
[OPSI 3] HAPUS ITEM?
  ↓ YA
KLIK DELETE PADA ITEM
  ↓ TIDAK
[OPSI 4] RESET TRANSAKSI?
  ↓ YA
KLIK RESET → KERANJANG KOSONG
  ↓ TIDAK
SELESAI
```

---

## 💡 Tips Penggunaan

1. **Cek Total Otomatis**: Total belanja akan otomatis terupdate setiap kali menambah atau menghapus item
2. **Validasi Input**: Jika input tidak valid, akan muncul snackbar dengan pesan error
3. **Format Rupiah**: Semua harga ditampilkan dalam format Rp dengan angka satuan tanpa desimal
4. **Nomor Transaksi Unik**: Setiap transaksi mendapat nomor unik berdasarkan timestamp
5. **Print Struk**: Struk dapat dilihat di dialog dan dapat di-copy jika diperlukan

---

## 🧪 Testing Guide

### Jalankan Unit Test
```bash
flutter test test/unit_test.dart
```
Output yang diharapkan: ✅ Semua 11 test PASS

### Jalankan Integration Test
```bash
flutter test test/integration_test.dart
```
Output yang diharapkan: ✅ Semua 6 test PASS

### Jalankan Semua Test
```bash
flutter test
```
Output yang diharapkan: ✅ Semua 20 test PASS

---

## 📝 Catatan Implementasi

- **Language**: Dart/Flutter
- **Architecture**: Simple Model-View
- **Data Structure**: List-based items
- **Validation**: Exception-based (ArgumentError)
- **UI Framework**: Flutter Material Design
- **Testing**: flutter_test
- **State Management**: StatefulWidget

---

## 🚀 Deployment Notes

Aplikasi ini siap untuk:
- ✅ Pembelajaran/Educational purposes
- ✅ Demo transaksi sederhana
- ✅ Testing logika bisnis toko
- ✅ Basis untuk pengembangan lebih lanjut

Untuk production use, pertimbangkan:
- Integrasi database untuk menyimpan transaksi
- Payment gateway integration
- User authentication
- Inventory management
- Receipt printing
