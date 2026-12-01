# PRD — TrackerF

**Versi:** 0.1 (draft)
**Status:** Siap dikerjakan untuk MVP
**Pemilik:** Pribadi (portofolio + pemakaian harian)

---

## 1. Latar Belakang

Mahasiswa biasanya punya uang masuk yang tidak teratur (kiriman orang tua, beasiswa, kerja sampingan) dan pengeluaran kecil yang sering (makan, bensin, kopi). Aplikasi pencatat keuangan yang ada umumnya terlalu rumit, penuh iklan, atau butuh akun dan internet. TrackerF dibuat sebagai alternatif yang cepat, ringan, dan fokus pada satu hal: **mencatat transaksi harian dengan sesedikit mungkin ketukan**.

Proyek ini juga berfungsi sebagai showcase teknis (Flutter + SQLite lokal) di GitHub.

## 2. Tujuan

### Tujuan produk
- Pengguna bisa mencatat satu transaksi dalam **kurang dari 10 detik**.
- Pengguna selalu bisa melihat saldo, total pemasukan, dan total pengeluaran saat ini di satu layar.
- Berjalan sepenuhnya tanpa internet.

### Tujuan teknis
- Struktur kode bersih (UI / Provider / Repository / Database) sehingga layak jadi portofolio.
- Build APK rilis yang bisa dipasang manual di HP Android.

### Bukan tujuan (Non-goals) untuk MVP
- Sinkronisasi cloud, login, atau multi-device.
- Rilis ke Play Store.
- Multi-mata-uang, konversi kurs.
- Scan struk / OCR, integrasi bank / e-wallet.
- Notifikasi dan pengingat.
- Dukungan iOS.

## 3. Target Pengguna

**Persona utama: Fata, mahasiswa.**
- Memakai HP Android.
- Mencatat pengeluaran kecil berulang (makan, bensin, jajan) dan pemasukan tidak rutin.
- Ingin aplikasi yang cepat dan tampilannya enak dilihat, tanpa fitur berlebihan.

## 4. Ruang Lingkup MVP

### 4.1 Fitur Wajib (Must Have)

| ID | Fitur | Deskripsi |
|---|---|---|
| F-01 | Tambah transaksi | Input nominal lewat custom numpad, pilih tipe (Income/Expense), pilih kategori, tanggal, dan catatan opsional. |
| F-02 | Toggle Income/Expense | Switcher di layar input untuk mengganti tipe transaksi; daftar kategori menyesuaikan tipe. |
| F-03 | Pilih kategori | Chip horizontal untuk akses cepat dan layar grid 4 kolom untuk pilihan lengkap berdasarkan ikon. |
| F-04 | Dashboard | Menampilkan saldo, total pemasukan, total pengeluaran, dan daftar transaksi terbaru. Update otomatis setelah ada transaksi baru. |
| F-05 | Daftar transaksi | Riwayat transaksi diurutkan dari terbaru, dikelompokkan per tanggal. |
| F-06 | Edit & hapus transaksi | Ketuk transaksi untuk mengubah; hapus dengan konfirmasi. |
| F-07 | Kategori default | Seed kategori bawaan untuk income dan expense saat aplikasi pertama dibuka. |
| F-08 | Halaman Akun | Profil lokal dan pengaturan dengan data dummy (nama, info akun). |
| F-09 | Bottom navigation + FAB | Navigasi bawah dengan FAB hijau tua bulat di tengah untuk membuka layar tambah transaksi. |

### 4.2 Fitur Opsional (Nice to Have, setelah MVP)
- Filter transaksi per rentang tanggal / bulan.
- Ringkasan bulanan per kategori (daftar atau chart sederhana).
- Kelola kategori (tambah, ubah, hapus).
- Ekspor data ke CSV.
- Backup dan restore file database secara manual.
- Mode gelap.

## 5. User Stories

1. Sebagai mahasiswa, saya ingin menekan tombol `+`, mengetik nominal dengan numpad, memilih kategori, lalu menyimpan, supaya pencatatan cepat.
2. Sebagai mahasiswa, saya ingin langsung melihat saldo saya berubah di Dashboard setelah mencatat, supaya saya tahu sisa uang saya.
3. Sebagai mahasiswa, saya ingin membedakan pemasukan dan pengeluaran dengan jelas, supaya tidak salah catat.
4. Sebagai mahasiswa, saya ingin memperbaiki atau menghapus transaksi yang salah input.
5. Sebagai mahasiswa, saya ingin aplikasi tetap jalan tanpa internet.

## 6. Alur Utama

**Tambah transaksi**
1. Pengguna menekan FAB `+` di bottom navigation.
2. Layar **Tambah Pengeluaran** terbuka dengan tipe default **Expense**.
3. Pengguna mengetik nominal lewat custom numpad (keyboard OS tidak muncul).
4. Pengguna memilih kategori dari chip horizontal, atau membuka grid lewat "lihat semua".
5. (Opsional) mengubah tanggal (default: hari ini) dan mengisi catatan.
6. Pengguna menekan tombol simpan; data masuk ke SQLite, layar tertutup, Dashboard ter-update.

**Validasi**
- Nominal harus lebih dari 0.
- Kategori wajib dipilih.
- Tombol simpan nonaktif sampai kedua syarat terpenuhi.

## 7. Kebutuhan Layar

| Layar | Isi utama |
|---|---|
| **Dashboard** | Kartu saldo, ringkasan income/expense, daftar transaksi terbaru. |
| **Add Transaction** | Toggle Income/Expense, tampilan nominal besar, chip kategori horizontal, field tanggal & catatan, custom numpad. |
| **Select Category** | Grid 4 kolom ikon kategori sesuai tipe aktif. |
| **Akun** | Profil lokal dan pengaturan (data dummy). |
| **Bottom Navigation** | Tab navigasi dengan FAB hijau tua bulat di tengah. |

Detail visual ada di `design.md`.

## 8. Kebutuhan Non-Fungsional

- **Offline-first:** tidak ada akses jaringan sama sekali.
- **Performa:** layar tambah transaksi terbuka dalam kurang dari 300 ms; Dashboard tetap lancar dengan minimal 10.000 transaksi.
- **Ukuran:** APK rilis sekecil mungkin; tidak ada aset berat.
- **Kompatibilitas:** Android 8.0 (API 26) ke atas (usulan; sesuaikan dengan HP pengguna).
- **Privasi:** semua data hanya ada di perangkat.
- **Keandalan:** transaksi tidak boleh hilang saat aplikasi ditutup paksa; tulis ke DB langsung saat simpan.
- **Lokalisasi:** UI berbahasa Indonesia, format `Rp 1.250.000`.

## 9. Arsitektur Singkat

```
UI (Screens/Widgets)
   ↓ memanggil
Provider (ChangeNotifier) — state & kalkulasi saldo
   ↓
Repository — query & mapping
   ↓
DatabaseHelper — sqflite
```

## 10. Skema Database

### Tabel `categories`
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | INTEGER PK AUTOINCREMENT | |
| `name` | TEXT NOT NULL | cth: Food, Gas, Allowance |
| `icon_code` | INTEGER NOT NULL | codePoint ikon Material |
| `type` | TEXT NOT NULL | `income` atau `expense` |

### Tabel `transactions`
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | INTEGER PK AUTOINCREMENT | |
| `amount` | INTEGER NOT NULL | rupiah utuh, lebih dari 0 |
| `type` | TEXT NOT NULL | `income` atau `expense` |
| `category_id` | INTEGER NOT NULL | FK → `categories.id` |
| `date` | TEXT NOT NULL | ISO 8601 |
| `note` | TEXT | opsional |

> **Catatan keputusan:** ringkasan awal menyebut `amount` bertipe REAL/double. Di sini dipilih INTEGER karena rupiah tidak memakai desimal dan menghindari galat floating point. Jika ingin tetap REAL, ubah di sini dan di `agents.md`.

**Kategori default (usulan)**
- Expense: Food, Transport/Gas, Shopping, Entertainment, Education, Bills, Health, Other.
- Income: Allowance, Salary/Part-time, Scholarship, Gift, Other.

**Kalkulasi**
- Total income = `SUM(amount) WHERE type='income'`
- Total expense = `SUM(amount) WHERE type='expense'`
- Saldo = total income − total expense

## 11. Roadmap Pengembangan

| Fase | Pekerjaan | Hasil |
|---|---|---|
| 1 | `flutter create tracker_f`, rapikan struktur folder | Project jalan di HP fisik |
| 2 | Tambah dependency (`sqflite`, `path_provider`, `provider`) | `pubspec.yaml` siap |
| 3 | `database_helper.dart`: buat tabel + seed kategori | DB terbentuk saat first run |
| 4 | Model + repository + provider | Logika data & saldo teruji |
| 5 | Tema (warna, radius, shadow) sesuai `design.md` | Tema global siap |
| 6 | UI: `CustomNumpad`, Add Transaction, Select Category | Bisa mencatat transaksi |
| 7 | UI: Dashboard, daftar transaksi, Account, bottom nav + FAB | Alur utama lengkap |
| 8 | Edit/hapus, validasi, polishing, test | MVP stabil |
| 9 | `flutter build apk --release`, kirim ke HP, install | APK terpasang |
| 10 | README + screenshot di GitHub | Siap showcase |

## 12. Kriteria Penerimaan MVP

- [ ] Transaksi income dan expense bisa ditambah, diubah, dan dihapus.
- [ ] Nominal diinput hanya lewat custom numpad.
- [ ] Saldo di Dashboard otomatis ter-update setelah perubahan transaksi.
- [ ] Data tetap ada setelah aplikasi ditutup dan dibuka lagi.
- [ ] Aplikasi berjalan penuh tanpa internet.
- [ ] Tidak ada gradient pada elemen interaktif; warna primer `#045C4A` dan kartu saldo `#025544`.
- [ ] `flutter analyze` bersih dan APK rilis bisa dipasang di HP.

## 13. Risiko & Pertanyaan Terbuka

| Item | Catatan |
|---|---|
| Tipe `amount` | Diusulkan INTEGER; konfirmasi. |
| Format `date` | ISO string vs epoch; pilih satu dan konsisten. |
| Hapus kategori yang dipakai transaksi | Perlu aturan (larang hapus atau pindahkan ke "Other"); relevan saat fitur kelola kategori dibuat. |
| Kehilangan data saat uninstall | Data lokal hilang bila aplikasi di-uninstall; backup manual masuk daftar opsional. |
| Nama proyek | Ringkasan awal memakai "Fata Budget Tracker"; nama final adalah **TrackerF**. |
