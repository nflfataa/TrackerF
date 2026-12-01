# AGENTS.md — TrackerF

Panduan untuk AI coding agent (Claude Code, Copilot, Cursor, dll.) yang bekerja di repo ini. Baca file ini sebelum mengubah kode. Untuk detail produk lihat `prd.md`, untuk detail visual lihat `design.md`.

## 1. Ringkasan Proyek

**TrackerF** adalah aplikasi pencatat keuangan harian (pemasukan & pengeluaran) untuk mahasiswa.

- Platform: Android saja (APK, sideload manual, pemakaian pribadi).
- Arsitektur: **100% offline-first**. Tidak ada server, tidak ada API, tidak ada akun cloud.
- Repo juga berfungsi sebagai portofolio teknis di GitHub, jadi kode harus rapi dan mudah dibaca.

## 2. Tech Stack

| Bagian | Pilihan |
|---|---|
| Framework | Flutter (Dart) |
| Database lokal | `sqflite` (+ `path`, `path_provider`) |
| State management | `provider` (`ChangeNotifier`) |
| Dev environment | VS Code di Windows, HP Android fisik via USB debugging |
| Version control | Git + GitHub |

Jangan menambah dependency baru tanpa alasan jelas. Setiap penambahan harus disebut di pesan commit/PR dan ditulis di bagian "Dependencies" di bawah.

## 3. Perintah Penting

```bash
flutter pub get                 # install dependency
flutter analyze                 # wajib bersih sebelum commit
dart format .                   # format kode
flutter test                    # jalankan test
flutter run                     # jalankan di HP fisik (USB debugging aktif)
flutter build apk --release     # build APK -> build/app/outputs/flutter-apk/app-release.apk
```

Selesaikan sebuah perubahan hanya jika `flutter analyze` tanpa error/warning dan `flutter test` lulus.

## 4. Struktur Folder

```
lib/
├── main.dart                  # entry point, setup Provider & tema
├── app.dart                   # MaterialApp, routing
├── core/
│   ├── theme/                 # app_colors.dart, app_theme.dart, app_text_styles.dart
│   ├── constants/             # konstanta umum, daftar kategori default
│   └── utils/                 # formatter rupiah, formatter tanggal
├── data/
│   ├── database/
│   │   └── database_helper.dart   # init DB, create table, seed kategori
│   ├── models/                # category.dart, transaction.dart (fromMap/toMap)
│   └── repositories/          # category_repository.dart, transaction_repository.dart
├── providers/                 # transaction_provider.dart, category_provider.dart
└── ui/
    ├── screens/               # dashboard, add_transaction, select_category, account
    └── widgets/               # custom_numpad, category_chip, category_grid_item, dll.
test/
```

Aturan lapisan: **UI → Provider → Repository → DatabaseHelper**. UI tidak boleh memanggil `sqflite` langsung.

## 5. Aturan Wajib (Non-Negotiable)

1. **Offline total.** Jangan menambah panggilan jaringan, analytics, atau SDK yang butuh internet. Font dan aset harus di-bundle di `assets/`, bukan diunduh saat runtime.
2. **Tanpa gradient** pada elemen interaktif (tombol, FAB, chip, toggle). Gunakan warna solid.
3. **Tanpa keyboard OS** untuk input nominal. Gunakan `CustomNumpad` sendiri; jangan pakai `TextField` dengan keyboard sistem untuk jumlah uang.
4. **Warna dan ukuran hanya dari tema.** Jangan hardcode hex atau angka radius di widget. Ambil dari `AppColors` / `AppTheme`.
5. **Widget terpisah.** `CustomNumpad` harus menjadi widget mandiri yang reusable.
6. **Saldo selalu dihitung dari data transaksi** (bukan disimpan sebagai kolom terpisah), supaya tidak bisa tidak sinkron.
7. **Provider harus memanggil `notifyListeners()`** setiap kali transaksi ditambah, diubah, atau dihapus, sehingga Dashboard langsung update.

## 6. Konvensi Kode

- Dart null-safe, ikuti `flutter_lints` bawaan.
- Nama file `snake_case.dart`, kelas `PascalCase`, variabel dan fungsi `camelCase`.
- Gunakan `const` constructor bila memungkinkan.
- Satu widget publik per file. Widget kecil yang hanya dipakai satu layar boleh private (`_NamaWidget`) di file yang sama.
- Pisahkan logika dari UI. Perhitungan (total, saldo, filter) berada di provider/repository, bukan di `build()`.
- Operasi database selalu `async`/`await` dan dibungkus `try/catch` di repository; error diteruskan ke provider sebagai state yang bisa ditampilkan.
- Komentar dalam Bahasa Indonesia atau Inggris, tapi konsisten per file. Nama identifier tetap Bahasa Inggris.
- Teks UI untuk pengguna berbahasa Indonesia.

## 7. Aturan Data

- Mata uang: **Rupiah (IDR)**. Simpan `amount` sebagai `INTEGER` (rupiah utuh) untuk menghindari galat floating point. Format tampilan: `Rp 1.250.000`.
- `date` disimpan sebagai string ISO 8601 (`yyyy-MM-ddTHH:mm:ss`) atau epoch milidetik; pilih satu dan pakai konsisten (lihat `prd.md`).
- `type` hanya bernilai `income` atau `expense`.
- `category_id` adalah foreign key ke `categories.id`. Aktifkan `PRAGMA foreign_keys = ON` saat membuka DB.
- Perubahan skema wajib menaikkan `version` database dan menyediakan `onUpgrade` (migrasi), jangan menghapus data pengguna.
- Seed kategori default dijalankan sekali di `onCreate`.

## 8. Testing

- Unit test untuk: formatter rupiah, kalkulasi saldo/total, `fromMap`/`toMap` model, logika input `CustomNumpad`.
- Repository diuji dengan `sqflite_common_ffi` (in-memory) bila perlu menambah dev dependency.
- Uji manual di HP fisik untuk alur: tambah transaksi → saldo Dashboard berubah.

## 9. Git & Commit

- Branch utama: `main`. Fitur baru lewat branch `feat/<nama>`, perbaikan `fix/<nama>`.
- Pesan commit mengikuti Conventional Commits: `feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:`.
- Jangan commit: `build/`, `.dart_tool/`, keystore/`key.properties`, file `.apk`.

## 10. Hal yang Perlu Ditanyakan Dulu

Berhenti dan tanya pemilik proyek sebelum:
- Menambah dependency baru atau mengubah stack.
- Mengubah skema database yang sudah berjalan.
- Menambah fitur di luar cakupan `prd.md` (misalnya sync cloud, login, multi-mata-uang).
- Menyimpang dari panduan di `design.md`.

## 11. Dependencies (Daftar Resmi)

- `sqflite`
- `path`
- `path_provider`
- `provider`
- `intl` (format rupiah dan tanggal) — usulan, konfirmasi sebelum ditambahkan
