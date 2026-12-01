# TrackerF — Personal Finance Tracker for Students

<p align="center">
  <b>Aplikasi pencatat keuangan harian mahasiswa yang cepat, ringan, dan 100% offline-first.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/Database-SQLite%20(sqflite)-003B57?logo=sqlite" alt="SQLite"/>
  <img src="https://img.shields.io/badge/Architecture-Offline--First-045C4A" alt="Offline-First"/>
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android" alt="Android"/>
</p>

<p align="center">
  <a href="https://github.com/nflfataa/TrackerF/releases/latest">
    <img src="https://img.shields.io/badge/Download%20APK-v1.0.3-025544?style=for-the-badge&logo=android&logoColor=white" alt="Download APK"/>
  </a>
</p>

---

## 📖 Tentang TrackerF

Mahasiswa sering kali memiliki pemasukan tidak teratur (kiriman orang tua, beasiswa, *part-time*) dan pengeluaran kecil berulang (makan, bensin, fotokopi, nongkrong). Banyak aplikasi keuangan yang ada saat ini terlalu rumit, penuh iklan, atau mewajibkan login dan koneksi internet.

**TrackerF** hadir dengan satu fokus utama: **mencatat transaksi harian dalam waktu kurang dari 10 detik** dengan tampilan modern, bersih, dan tanpa hambatan.

### ✨ Fitur Utama

- ⚡ **Input Cepat dengan Custom Numpad:** Input nominal tanpa memunculkan keyboard sistem operasi. Dilengkapi tombol shortcut `000` khusus mata uang Rupiah.
- 🔀 **Switcher Dinamis (Expense / Income):** Kategori menyesuaikan secara instan saat tipe transaksi diubah.
- 🏷️ **Pilihan Kategori Lengkap:** Chip horizontal untuk akses kilat dan grid 4 kolom dengan visual ikon berwarna serta dukungan tambah kategori kustom.
- 💳 **Dashboard & Saldo Real-Time:** Menampilkan total saldo, total pemasukan, total pengeluaran, serta daftar transaksi terbaru secara otomatis.
- 🛡️ **100% Offline-First & Privat:** Seluruh data tersimpan secara lokal di SQLite perangkat Anda. Tidak ada analitik, tidak ada sinkronisasi server, dan data tidak pernah keluar dari HP Anda.
- 📊 **Statistik & Analisis Pengeluaran:** Memantau persentase alokasi pengeluaran per kategori.
- 🎨 **Desain Emerald & Konsisten:** Mengikuti panduan warna solid hijau zamrud (`#045C4A`), kartu saldo `#025544`, latar mint, radius sudut konsisten, dan bayangan lembut tanpa gradien pada elemen interaktif.

---

## 🛠️ Tech Stack & Arsitektur

| Lapisan | Teknologi | Deskripsi |
|---|---|---|
| **Framework** | [Flutter](https://flutter.dev/) | UI toolkit cross-platform |
| **Bahasa** | [Dart](https://dart.dev/) | Type-safe, null-safe |
| **State Management** | [Provider](https://pub.dev/packages/provider) | `ChangeNotifier` untuk manajemen state reaktif |
| **Penyimpanan Lokal** | [sqflite](https://pub.dev/packages/sqflite) | SQLite lokal dengan penegakan relasi foreign key |
| **Formatting** | [intl](https://pub.dev/packages/intl) | Pemformatan mata uang Rupiah dan tanggal ISO 8601 |

### Pola Arsitektur (Layered)

```
UI (Screens / Widgets)
       ↓
Provider (State Management & Dynamic Balance Calculation)
       ↓
Repository (Data Query & Entity Mapping)
       ↓
DatabaseHelper (SQLite Engine)
```

> **Aturan Keuangan:** Saldo dihitung secara dinamis dari formula `Total Pemasukan − Total Pengeluaran` (bukan disimpan di kolom terpisah) untuk menjamin data selalu akurat dan anti-desinkronisasi.

---

## 📂 Struktur Direktori

```
lib/
├── main.dart                  # Entry point, kunci orientasi portrait, status bar
├── app.dart                   # MultiProvider setup, tema global & routing
├── core/
│   ├── theme/                 # app_colors.dart, app_theme.dart, app_text_styles.dart
│   ├── constants/             # app_constants.dart, default_categories.dart
│   └── utils/                 # currency_formatter.dart, date_formatter.dart
├── data/
│   ├── database/              # database_helper.dart (SQLite init, schema v1, foreign keys)
│   ├── models/                # category_model.dart, transaction_model.dart
│   └── repositories/          # category_repository.dart, transaction_repository.dart
├── providers/                 # category_provider.dart, transaction_provider.dart
└── ui/
    ├── screens/               # dashboard, add_transaction, select_category, transactions, analytics, main
    └── widgets/               # custom_numpad, category_chip, category_grid_item, transaction_card, confirmation_dialog
test/
└── unit/                      # Unit test untuk currency formatter, model, dan kalkulasi saldo
```

---

## 📲 Cara Memasang (Install) di HP Android

Anda dapat memasang aplikasi ini ke perangkat Android fisik dengan dua metode berikut:

### Metode 1: Build File APK Release (Paling Direkomendasikan)

Metode ini menghasilkan file instalasi `.apk` mandiri yang siap dipasang langsung di HP Anda.

1. **Buka terminal** di dalam folder proyek ini:
   ```bash
   cd D:\Taa\Program\Project\TrackerF
   ```
2. **Unduh dependensi proyek:**
   ```bash
   flutter pub get
   ```
3. **Build APK Release:**
   ```bash
   flutter build apk --release
   ```
4. **Temukan file APK:**
   Setelah proses selesai, file APK berada di:
   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```
5. **Kirim & Pasang di HP:**
   - Salin file `app-release.apk` ke HP Anda (melalui kabel USB, WhatsApp Web, Google Drive, atau Quick Share).
   - Buka pengelola file (*File Manager*) di HP, ketuk file `app-release.apk`.
   - Jika muncul dialog *"Izinkan penginstalan dari sumber ini"*, aktifkan izin tersebut.
   - Tekan **Install** dan buka TrackerF.

---

### Metode 2: Langsung Menggunakan Kabel USB (Mode Debugging)

Gunakan metode ini jika Anda ingin langsung menjalankan aplikasi dari laptop/PC ke HP Android secara live:

1. **Aktifkan Opsi Pengembang & USB Debugging di HP Android:**
   - Masuk ke **Pengaturan** > **Tentang Ponsel** (*About Phone*).
   - Ketuk menu **Nomor Bentukan** (*Build Number*) sebanyak 7 kali berturut-turut.
   - Kembali ke Pengaturan utama > buka **Opsi Pengembang** (*Developer Options*).
   - Aktifkan toggle **USB Debugging**.
2. **Sambungkan HP ke Laptop/PC dengan kabel data USB:**
   - Pada layar HP, pilih mode transfer **Transfer File (MTP)**.
   - Centang opsi *"Selalu izinkan dari komputer ini"*, lalu ketuk **Izinkan / OK**.
3. **Cek koneksi perangkat:**
   ```bash
   flutter devices
   ```
4. **Jalankan aplikasi:**
   ```bash
   flutter run
   ```
   Aplikasi akan otomatis di-compile, dipasang, dan langsung terbuka di layar HP Anda.

---

## 🧪 Menjalankan Pengujian (Testing)

Proyek ini telah dilengkapi dengan unit test untuk memvalidasi logika inti:

```bash
# Menjalankan seluruh pengujian unit
flutter test

# Memeriksa kepatuhan linter Dart/Flutter
flutter analyze
```

---

## 📄 Lisensi

Proyek ini dibuat untuk keperluan portofolio teknis dan penggunaan pribadi.
Bebas digunakan dan dimodifikasi untuk tujuan pembelajaran.
