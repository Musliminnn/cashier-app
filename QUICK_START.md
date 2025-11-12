# 🚀 Quick Start Guide

## Langkah 1: Pastikan Flutter Sudah Terinstall

```bash
flutter doctor
```

Jika Flutter belum di PATH, tambahkan:
```bash
export PATH="$PATH:$HOME/flutter/bin"
# Atau lokasi Flutter Anda
```

## Langkah 2: Install Dependencies

```bash
flutter pub get
```

## Langkah 3: Start Emulator

1. Buka **Android Studio**
2. Klik **Device Manager** (atau Tools > Device Manager)
3. Start emulator **Android_Emu** (atau emulator lain)
4. Tunggu sampai emulator fully booted

## Langkah 4: Cek Device Terdeteksi

```bash
flutter devices
```

Output yang diharapkan:
```
Android SDK built for x86 (mobile) • emulator-5554 • android-x86 • Android 13 (API 33)
```

## Langkah 5: Run App

### Option A: Menggunakan script (recommended)
```bash
./run.sh
```

### Option B: Manual
```bash
flutter run
```

### Option C: VS Code
1. Open project di VS Code
2. Press `F5` atau click **Run > Start Debugging**

## 🎯 App Features

Setelah app running, Anda bisa:

1. **Dashboard** - Lihat summary penjualan hari ini
2. **Inventory** - Kelola produk (sudah ada 10 sample products)
3. **Transaction** - Buat transaksi penjualan baru
4. **Finance** - Lihat laporan keuangan & charts

## ⌨️ Keyboard Shortcuts (saat app running)

- `r` - Hot reload (update UI tanpa restart)
- `R` - Hot restart (restart app)
- `p` - Toggle grid overlay
- `o` - Toggle platform
- `q` - Quit

## 📝 Sample Data

App sudah include sample data:
- ✅ 10 Products (buah & sayuran)
- ✅ 1 Sample transaction

## 🐛 Troubleshooting

### Emulator tidak terdeteksi
```bash
adb kill-server
adb start-server
flutter devices
```

### Build errors
```bash
flutter clean
flutter pub get
flutter run
```

### Hot reload tidak bekerja
Press `R` untuk hot restart

---

**Happy Coding! 🎉**
