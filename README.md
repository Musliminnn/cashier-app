# Cashier App - POS Buah & Sayur 🍎🥬

Complete POS (Point of Sale) application untuk toko buah dan sayur, dibangun dengan Flutter.

## ✨ Features

### 📊 Dashboard
- Real-time sales summary
- Today's transactions overview
- Low stock alerts
- Quick statistics (sales, profit, transactions, products)

### 📦 Inventory Management
- Add, edit, and delete products
- Track stock levels
- Product categorization (Fresh/Wet, Dry)
- Multiple unit types (kg, pcs, bundle, pack, gram)
- Search functionality
- Low stock warnings

### 🛒 Transaction Management
- Create new sales transactions
- Add multiple items per transaction
- Real-time cart management
- Auto-calculate totals and change
- Receipt generation
- Stock auto-reduction

### 💰 Financial Reports
- Daily, weekly, and monthly reports
- Profit calculations
- Sales analytics
- Visual charts (weekly sales trend)
- Top selling products

## 🛠 Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod
- **Local Database**: Hive
- **UI**: Material 3 Design
- **Charts**: fl_chart

## 📁 Project Structure

```
lib/
├── main.dart                      # App entry point
├── core/
│   ├── constants/
│   │   ├── app_constants.dart    # App-wide constants
│   │   └── app_theme.dart        # Material 3 theme
│   └── utils/
│       ├── currency_formatter.dart
│       └── date_formatter.dart
├── data/
│   ├── models/                    # Hive models
│   │   ├── product.dart
│   │   ├── transaction.dart
│   │   └── transaction_item.dart
│   └── db/
│       ├── database_helper.dart
│       └── data_seeder.dart      # Sample data
├── providers/                     # Riverpod providers
│   ├── product_provider.dart
│   ├── transaction_provider.dart
│   └── finance_provider.dart
└── ui/
    ├── pages/                     # All screens
    └── widgets/                   # Reusable widgets
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>= 3.0.0)
- Dart SDK
- Android Studio dengan Emulator
- VS Code dengan Flutter extensions (optional)

### Installation

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Verify Flutter setup**
   ```bash
   flutter doctor
   ```

3. **Check connected devices**
   ```bash
   flutter devices
   ```

   Pastikan emulator Anda muncul di list.

### Running the App

1. **Start Android Emulator dari Android Studio**
   - Buka Android Studio
   - Device Manager > Start emulator

2. **Run aplikasi**
   ```bash
   flutter run
   ```

   Or with specific device:
   ```bash
   flutter run -d <device_id>
   ```

### Build APK

```bash
# Debug APK
flutter build apk

# Release APK
flutter build apk --release

# Split APK per ABI (ukuran lebih kecil)
flutter build apk --split-per-abi
```

## 📝 Sample Data

App otomatis seed sample data saat pertama kali dijalankan:

**Products (10 items):**
- Apel Malang
- Jeruk Pontianak
- Pisang Cavendish
- Mangga Harum Manis
- Semangka
- Tomat
- Wortel
- Bayam
- Kentang
- Bawang Merah

**Sample Transaction:**
Pre-populated untuk testing

## 🎯 How to Use

### Adding Products
1. Tap **Inventory** tab
2. Tap **+** icon
3. Fill product details
4. Tap **Tambah**

### Creating Transaction
1. Tap **Transaction** tab
2. Tap products to add to cart
3. Adjust quantities
4. Tap **Proses Pembayaran**
5. Enter payment amount
6. View receipt

### Viewing Reports
1. Tap **Finance** tab
2. View daily/weekly/monthly reports
3. Check top selling products
4. Analyze sales trends

## 🔧 Development

### Hot Reload
Saat app running, press:
- `r` untuk hot reload
- `R` untuk hot restart
- `q` untuk quit

### Clearing Data
Jika ingin reset database:
- Uninstall app dari emulator
- Atau hapus app data di Settings

## 🐛 Troubleshooting

### Issue: Emulator tidak terdeteksi
**Solution:**
```bash
# Restart ADB
adb kill-server
adb start-server
adb devices
```

### Issue: Build errors
**Solution:**
```bash
flutter clean
flutter pub get
flutter run
```

### Issue: Hot reload tidak bekerja
**Solution:** Restart app dengan `R` atau `flutter run` ulang

## 📱 Screenshots

[Screenshots akan muncul setelah app running]

## 📄 License

This project is for educational purposes.

## 🤝 Contributing

Feel free to fork and modify untuk kebutuhan Anda.

## 📧 Support

Untuk pertanyaan atau feedback, silakan create issue di repository.

---

**Built with ❤️ using Flutter**
