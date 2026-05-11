# 🗂️ Struktur Aplikasi & Navigation Flow

## Visual App Structure

```
┌─────────────────────────────────────────────────┐
│           TOKO BAHAN MAKANAN APP                │
│                   (Main)                        │
└────────────────┬────────────────────────────────┘
                 │
                 ▼
         ┌──────────────────┐
         │ MainNavigationPage│
         │  (State Manager) │
         └────────┬─────────┘
                  │
    ┌─────────────┼──────────┬──────────┐
    │             │          │          │
    ▼             ▼          ▼          ▼
┌─────────┐  ┌──────────┐ ┌────────┐ ┌──────────┐
│HomePage │  │HistoryPage│ │ProfilePage│SettingsPage
│(Shopping)  │(Tracking)│ │(Edit)  │(Config)│
└─────────┘  └──────────┘ └────────┘ └──────────┘
    │             │          │          │
    └─────────────┼──────────┼──────────┘
                  │
            ┌─────▼──────┐
            │Bottom NavBar│
            │  (4 Tabs)   │
            └─────────────┘
```

---

## Navigation Hierarchy

```
MyApp
├── MainNavigationPage
│   ├── BottomNavigationBar (4 items)
│   │   ├── Beranda (index 0)
│   │   ├── Riwayat (index 1)
│   │   ├── Profil (index 2)
│   │   └── Pengaturan (index 3)
│   │
│   └── Pages (conditional rendering)
│       ├── HomePage
│       │   ├── AppBar
│       │   ├── Greeting Section
│       │   ├── Product Selection
│       │   ├── Quantity Input
│       │   ├── Shopping Cart List
│       │   ├── Total Display
│       │   └── Action Buttons
│       │
│       ├── HistoryPage
│       │   ├── AppBar
│       │   ├── Summary Cards
│       │   ├── Filter Chips
│       │   └── Transaction List
│       │
│       ├── ProfilePage
│       │   ├── AppBar (with Edit button)
│       │   ├── Avatar
│       │   ├── Edit Mode Toggle
│       │   ├── Form Fields
│       │   ├── Member Since
│       │   └── Stats Cards
│       │
│       └── SettingsPage
│           ├── AppBar
│           ├── Notifications Section
│           ├── Display Section
│           ├── Preferences Section
│           ├── Security & Privacy Section
│           ├── About Section
│           └── Logout Button
```

---

## Data Flow Diagram

```
┌──────────────────────────────────────────────────┐
│        MainNavigationPage                        │
│                                                  │
│  User user = ...                                │
│  void updateUser(User) → setState()             │
└──────────┬──────────────────────────────────────┘
           │
    ┌──────┴──────────────────────┐
    │                             │
    ▼                             ▼
┌──────────────┐         ┌─────────────────┐
│ HomePage     │         │ ProfilePage     │
│              │         │                 │
│ receives:    │         │ receives:       │
│ - User       │         │ - User          │
│              │         │ - onUserChanged │
│ displays:    │         │                 │
│ - user.nama  │         │ onEdit: calls   │
│              │         │ onUserChanged() │
│              │         │ with new User   │
│              │         │                 │
│              │         │ triggers:       │
│              │         │ setState() in   │
│              │         │ MainNavigation  │
└──────────────┘         └─────────────────┘
```

---

## File Organization

```
📦 project_root
├── 📂 android/              # Android native
├── 📂 ios/                  # iOS native
├── 📂 lib/                  # Dart code
│   ├── main.dart            ✅ Main entry point + Navigation
│   │
│   ├── 📂 models/           # Data models
│   │   ├── barang.dart      ✅ Product model
│   │   ├── item_transaksi.dart  ✅ Cart item model
│   │   ├── transaksi.dart   ✅ Transaction model
│   │   └── user.dart        ✅ User profile model (NEW)
│   │
│   ├── 📂 pages/            # Screen pages (NEW)
│   │   ├── home_page.dart   ✅ Shopping home (NEW)
│   │   ├── profile_page.dart ✅ Profile management (NEW)
│   │   ├── history_page.dart ✅ Transaction history (NEW)
│   │   └── settings_page.dart ✅ App settings (NEW)
│   │
│   └── 📂 widgets/          # (Potential for future)
│
├── 📂 test/                 # Unit & widget tests
├── pubspec.yaml             # Dependencies
├── analysis_options.yaml    # Lint rules
├── FITUR_BARU.md           ✅ Features documentation (NEW)
├── PANDUAN_IMPLEMENTASI.md ✅ Implementation guide (NEW)
└── NAVIGATION_FLOW.md      ✅ This file (NEW)
```

---

## State Management Flow

### User Update Sequence

```
User mengedit profil
        │
        ▼
ProfilePage detects edit
        │
        ▼
Calls: widget.onUserChanged(newUser)
        │
        ▼
MainNavigationPage.updateUser(newUser)
        │
        ▼
setState() dipanggil
        │
        ▼
currentUser = newUser
        │
        ▼
HomePage & ProfilePage rebuild dengan user baru
        │
        ▼
UI terupdate di semua page
```

---

## Page Transition Diagram

```
┌────────────────────────────────────────────┐
│     Bottom Navigation Item Tapped           │
└────────┬─────────────────────────────────┬─┘
         │                                 │
    ┌────▼────┐                     ┌──────▼──┐
    │ Trigger │                     │Callback │
    │onTap()  │                     │onTapped()│
    └────┬────┘                     └──────┬──┘
         │                                 │
    ┌────▼───────────────────────────────┬┘
    │                                     │
    ▼                                     ▼
setState(() {              ┌──────────────────────┐
  _selectedIndex = index   │ pages[_selectedIndex]│
})                         │ widget builds        │
                           └──────────────────────┘
    │
    ▼
AnimationController (built-in)
    │
    ▼
Page transition with fade effect
    │
    ▼
New page displays
```

---

## Feature Mapping

| Feature | Page | Widget | File |
|---------|------|--------|------|
| Shopping | HomePage | HomePage | home_page.dart |
| Cart | HomePage | ListView | home_page.dart |
| Total | HomePage | Card | home_page.dart |
| Edit Profile | ProfilePage | TextField | profile_page.dart |
| View Transactions | HistoryPage | ListView | history_page.dart |
| Filter | HistoryPage | FilterChip | history_page.dart |
| Settings | SettingsPage | Switch/Dropdown | settings_page.dart |
| Navigation | Main | BottomNavigationBar | main.dart |
| State | Main | setState() | main.dart |

---

## Widget Tree Example

```
MyApp (StatelessWidget)
  └─ MaterialApp
      └─ MainNavigationPage (StatefulWidget)
          └─ Scaffold
              ├─ body: [
              │   HomePage (
              │     └─ Scaffold
              │         └─ SingleChildScrollView
              │             └─ Column
              │   )
              │   OR
              │   HistoryPage (...)
              │   OR
              │   ProfilePage (...)
              │   OR
              │   SettingsPage (...)
              │ ]
              └─ bottomNavigationBar: BottomNavigationBar
```

---

## User Interaction Flow

### 1. Shopping Flow
```
User opens app
    ↓
Homepage displays products
    ↓
Select product → Enter quantity
    ↓
Tap "Add to Cart"
    ↓
Item added to cart
    ↓
Repeat or view receipt
```

### 2. Profile Edit Flow
```
User taps Profile tab
    ↓
ProfilePage displays user data
    ↓
Tap Edit button
    ↓
Form becomes editable
    ↓
User changes data
    ↓
Tap checkmark button
    ↓
Data validated
    ↓
Saved and UI updated
```

### 3. Settings Flow
```
User taps Settings tab
    ↓
SettingsPage displays options
    ↓
User toggles or selects options
    ↓
Changes applied immediately
    ↓
Persisted (future: with local storage)
```

---

## API & Method References

### MainNavigationPage Methods
```dart
void _initializeUser()          // Initialize default user
void _updateUser(User newUser)  // Update user state
void _onNavItemTapped(int)      // Handle tab change
```

### HomePage Methods
```dart
void _tambahBarang()            // Add item to cart
void _hapusItem(int index)      // Remove item from cart
void _lihatStruk()              // Show receipt
void _resetTransaksi()          // Clear cart
void _showSnackBar(String)      // Show notification
```

### ProfilePage Methods
```dart
void _toggleEditMode()          // Toggle edit/view mode
void _showSnackBar(String)      // Show notification
String _formatDate(DateTime)    // Format date display
```

### HistoryPage Methods
```dart
String _formatDate(DateTime)    // Format date display
String _calculateTotalSpent()   // Calculate total spending
```

### SettingsPage Methods
```dart
void _showChangePasswordDialog() // Show password dialog
void _showAboutDialog()          // Show about dialog
void _showLogoutDialog()         // Show logout confirm
```

---

## Key Concepts Used

✅ **StatefulWidget** - For pages with state
✅ **StatelessWidget** - For stateless pages
✅ **Callback Functions** - For parent-child communication
✅ **setState()** - For rebuilding widgets
✅ **Dropdown** - For product/option selection
✅ **ListView** - For item lists
✅ **TextEditingController** - For form input
✅ **Dialog** - For confirmation/information
✅ **SnackBar** - For notifications
✅ **Material Design 3** - For UI components
✅ **Responsive Design** - Mobile-first approach

---

## Environment Setup

### Required
- Flutter SDK (3.11.4+)
- Dart SDK (included)
- IDE (VS Code / Android Studio)

### Dependencies
```yaml
flutter:
  sdk: flutter
cupertino_icons: ^1.0.8
intl: ^0.18.0
```

### Build Commands
```bash
# Get dependencies
flutter pub get

# Run app
flutter run

# Run on specific device
flutter run -d <device_id>

# Build APK
flutter build apk

# Build iOS
flutter build ios
```

---

## Performance Considerations

- ✅ Using `shrinkWrap: true` for nested ScrollViews
- ✅ `const` constructors for performance
- ✅ Proper `dispose()` for controllers
- ✅ ListView.builder for large lists
- ✅ Material colors optimized

---

## Future Enhancement Routes

```
Current App (v1.0)
        │
        ├─→ Add SQLite (v1.1)
        ├─→ Add Firebase (v1.2)
        ├─→ Add Payment (v1.3)
        ├─→ Add Analytics (v1.4)
        │
        └─→ Full Feature App (v2.0)
```

---

*Last Updated: May 7, 2026*
*For more details, see [FITUR_BARU.md](FITUR_BARU.md) and [PANDUAN_IMPLEMENTASI.md](PANDUAN_IMPLEMENTASI.md)*
