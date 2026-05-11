# 🔐 DOKUMENTASI FITUR LOGIN & REGISTER

**Status**: ✅ IMPLEMENTED  
**Tanggal**: May 7, 2026  
**Version**: 2.0.0

---

## 📋 OVERVIEW

Aplikasi sekarang dilengkapi dengan sistem autentikasi lengkap mencakup:
- ✅ **Login Page** - User login dengan email & password
- ✅ **Register Page** - Pendaftaran akun baru
- ✅ **Splash Screen** - Loading screen saat startup
- ✅ **Auth Service** - Backend untuk autentikasi
- ✅ **Local Storage** - Simpan data user di device
- ✅ **Profile Photo** - Upload & display foto profil
- ✅ **Session Management** - Maintain login state

---

## 🎯 FITUR UTAMA

### 1. **📝 REGISTER (Pendaftaran)**

**File**: `lib/pages/register_page.dart`

**Form Fields**:
- 📝 Nama Lengkap
- 📧 Email
- 🔐 Password (min 6 karakter)
- 🔐 Konfirmasi Password
- 📱 No. Telepon
- 📍 Alamat

**Validasi**:
- ✓ Semua field harus terisi
- ✓ Email format valid
- ✓ Password minimal 6 karakter
- ✓ Password & konfirmasi harus sama
- ✓ Email tidak boleh duplikat

**UI Features**:
- Gradient background hijau
- Back button untuk kembali ke login
- Smooth transitions
- Loading indicator saat proses
- Snackbar untuk feedback

**Flow**:
```
User buka Register Page
    ↓
Isi semua form fields
    ↓
Klik "Daftar"
    ↓
Validasi input
    ↓
Simpan ke SharedPreferences
    ↓
Auto login user
    ↓
Redirect ke Home
```

---

### 2. **🔑 LOGIN (Masuk)**

**File**: `lib/pages/login_page.dart`

**Form Fields**:
- 📧 Email
- 🔐 Password

**Features**:
- Toggle password visibility
- Email & password validation
- Remember login state
- Link ke halaman register

**UI Features**:
- Gradient background hijau
- Logo icon
- Smooth animations
- Loading indicator
- Snackbar feedback

**Flow**:
```
User buka Login Page
    ↓
Masukkan email & password
    ↓
Klik "Masuk"
    ↓
Validasi credentials
    ↓
Simpan session
    ↓
Redirect ke Home
```

---

### 3. **🎬 SPLASH SCREEN**

**File**: `lib/main.dart` - `SplashScreen`

**Fungsi**:
- Automatic redirect berdasarkan login status
- Loading animation 2 detik
- Smooth transition

**Logic**:
```
Buka Splash
    ↓
Check isLoggedIn()
    ↓
Tunggu 2 detik
    ↓
Jika login → Redirect /home
    ↓
Jika belum → Redirect /login
```

---

### 4. **🔐 AUTH SERVICE**

**File**: `lib/services/auth_service.dart`

**Methods**:
```dart
register()              // Daftar user baru
login()                 // Login existing user
logout()                // Logout & clear session
getCurrentUser()        // Get logged in user
updateUser()            // Update user profile
isLoggedIn()            // Check login status
isValidEmail()          // Validate email
isValidPassword()       // Validate password
```

**Data Storage**:
- **_usersKey**: Simpan semua users
- **_currentUserKey**: Simpan user login saat ini
- **Format**: JSON serialized data

---

### 5. **👤 PROFILE MANAGEMENT**

**File**: `lib/pages/profile_page.dart` - UPDATED

**New Features**:
- 📸 **Photo Upload** - Pilih foto dari gallery
- 🔒 **Logout Button** - Logout dengan konfirmasi
- 💾 **Save to LocalStorage** - Auto save setiap update
- 🖼️ **Display Photo** - Show foto di avatar

**Photo Upload Flow**:
```
Klik tombol Edit
    ↓
Klik icon kamera di avatar
    ↓
Pilih foto dari gallery
    ↓
Preview foto baru
    ↓
Klik centang untuk simpan
    ↓
Foto disimpan ke file path
    ↓
Data updated di SharedPreferences
```

**Photo Display**:
```
Jika ada foto:
    → Tampilkan foto dari file
Jika belum ada foto:
    → Tampilkan avatar dengan inisial
```

---

## 📱 NAVIGATION FLOW

### Auth Flow
```
┌─────────────────┐
│  Splash Screen  │
└────────┬────────┘
         │
    ┌────▼─────┐
    │Check Auth│
    └────┬─────┘
         │
    ┌────┴──────────┐
    │               │
    ▼               ▼
┌────────┐      ┌──────────┐
│ Login  │      │Main Home │
│Register│      │(if auth) │
└────────┘      └──────────┘
```

### Routes
```dart
/          → SplashScreen (auto redirect)
/login     → LoginPage
/register  → RegisterPage
/home      → MainNavigationPage
```

---

## 💾 DATA STORAGE

### SharedPreferences Keys

**users** (Map<String, User>)
```json
{
  "email@gmail.com": {
    "id": "123456",
    "nama": "Rina Wijaya",
    "email": "email@gmail.com",
    "password": "hashed_or_plain",
    "noTelepon": "081234567890",
    "alamat": "Jalan Mawar",
    "profileImagePath": "/path/to/image.jpg",
    "terdaftar": "2026-05-07T..."
  }
}
```

**current_user** (Current logged in user)
```json
{
  "id": "123456",
  "nama": "Rina Wijaya",
  "email": "email@gmail.com",
  ...
}
```

---

## 🔄 USER MODEL (Updated)

**File**: `lib/models/user.dart`

**Properties**:
```dart
String id                    // Unique user ID
String nama                  // Nama lengkap
String email                 // Email (unique)
String password              // Password (hashed later)
String noTelepon             // No. Telepon
String alamat                // Alamat
String? profileImagePath     // Path ke foto profil
DateTime terdaftar           // Tanggal daftar
```

**Methods**:
```dart
toJson()           // Convert to JSON
fromJson()         // Create from JSON
copyWith()         // Create modified copy
```

---

## 📦 DEPENDENCIES ADDED

```yaml
image_picker: ^1.0.0          # Pick foto dari gallery/camera
shared_preferences: ^2.2.0    # Local storage
path_provider: ^2.1.0         # Access file directories
```

---

## 🎨 UI DESIGN

### Color Scheme
- **Primary**: Colors.green (untuk branding)
- **Background**: Gradient hijau-hijau gelap
- **Text**: White on green
- **Inputs**: White textfields

### Components
- Gradient backgrounds
- Card layouts
- Rounded corners (BorderRadius.circular)
- Icons dari Material Icons
- Progress indicators
- Snackbar notifications

---

## 🔒 SECURITY NOTES

⚠️ **IMPORTANT**: Fitur ini menggunakan plain text password untuk demonstrasi. Untuk production:

1. **Hash Password** - Gunakan bcrypt atau argon2
2. **Encrypt Storage** - Encrypt data sensitive di SharedPreferences
3. **HTTPS Only** - Jika ada API backend
4. **Biometric Auth** - Add fingerprint/face recognition
5. **Token Based** - JWT tokens jika menggunakan API

---

## 🧪 TESTING CHECKLIST

- [ ] Register dengan data valid → User berhasil daftar
- [ ] Register dengan email duplikat → Error message
- [ ] Register dengan password < 6 chars → Error message
- [ ] Register dengan email invalid → Error message
- [ ] Login dengan credentials benar → Login berhasil
- [ ] Login dengan credentials salah → Error message
- [ ] Logout → Session clear & redirect ke login
- [ ] Close app & reopen → Auto login jika sudah login
- [ ] Upload foto profil → Foto tampil di avatar
- [ ] Edit profil & save → Data terupdate
- [ ] Password visibility toggle → Works correctly

---

## 📚 CARA MENGGUNAKAN

### Mendaftar User Baru
```
1. Buka aplikasi
2. Klik "Daftar di sini"
3. Isi semua form fields
4. Klik "Daftar"
5. ✅ Otomatis login & ke home
```

### Login User
```
1. Buka aplikasi
2. Masukkan email yang terdaftar
3. Masukkan password
4. Klik "Masuk"
5. ✅ Masuk ke home
```

### Edit Profil & Upload Foto
```
1. Di halaman Profil, klik Edit
2. Ubah data yang diinginkan
3. Klik icon kamera untuk upload foto
4. Pilih foto dari gallery
5. Klik centang untuk simpan
6. ✅ Profil terupdate dengan foto
```

### Logout
```
1. Di halaman Profil, klik Logout
2. Konfirmasi logout
3. ✅ Kembali ke login page
```

---

## 🚀 RUN & BUILD

### Run Aplikasi
```bash
flutter pub get
flutter run
```

### Build APK
```bash
flutter build apk --release
```

### Build iOS
```bash
flutter build ios --release
```

---

## 🐛 TROUBLESHOOTING

### Problem: "image_picker not found"
**Solution**: Run `flutter pub get`

### Problem: "SharedPreferences error"
**Solution**: Restart app atau clean build

### Problem: "Foto tidak tersimpan"
**Solution**: Check path permissions di AndroidManifest.xml & Info.plist

### Problem: "Login tidak bekerja"
**Solution**: Pastikan user sudah terdaftar dengan email yg sama

---

## 📝 SAMPLE ACCOUNTS

**Test Account 1**:
```
Email: user1@email.com
Password: password123
Nama: User Satu
```

**Test Account 2**:
```
Email: test@test.com
Password: test123456
Nama: Test User
```

---

## 🎓 TECH STACK

- **Framework**: Flutter
- **Language**: Dart
- **UI Components**: Material Design 3
- **Storage**: SharedPreferences
- **Image Picker**: image_picker package
- **File Path**: path_provider package

---

## 🔮 FUTURE ENHANCEMENTS

1. **Password Hashing** - Implement bcrypt
2. **Email Verification** - Send verification email
3. **Forgot Password** - Reset password flow
4. **Social Login** - Google, Facebook login
5. **Two-Factor Auth** - Add 2FA security
6. **Biometric Login** - Fingerprint/Face ID
7. **API Backend** - Connect to real backend
8. **User Roles** - Admin, customer, seller roles
9. **Profile Completion** - Required fields before using
10. **Account Verification** - Email/phone verification

---

## ✅ STATUS

| Feature | Status | Notes |
|---------|--------|-------|
| Register | ✅ DONE | Fully functional |
| Login | ✅ DONE | Fully functional |
| Logout | ✅ DONE | With confirmation |
| Photo Upload | ✅ DONE | Image picker integrated |
| LocalStorage | ✅ DONE | SharedPreferences |
| Validation | ✅ DONE | Email, password, etc |
| Session Mgmt | ✅ DONE | Auto login on startup |
| UI/UX | ✅ DONE | Modern design |

---

## 📞 SUPPORT

Untuk pertanyaan atau issue:
1. Check error message di snackbar
2. Lihat debug console untuk error details
3. Cek logs di running terminal

---

*Fitur autentikasi lengkap sudah siap digunakan! 🔐*
