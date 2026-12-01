# DESIGN — TrackerF

**Versi:** 2.0 (rombak total, menggantikan arah ungu)
**Referensi visual:** `image.png` — aplikasi Finora (emerald fintech).
**Sumber kebenaran:** dokumen ini untuk visual, `prd.md` untuk fitur, `agents.md` untuk aturan teknis.

Semua nilai warna, ukuran, radius, dan tipografi wajib menjadi token di `lib/core/theme/`. Widget tidak boleh memakai hex atau angka ajaib langsung.

Bila dokumen ini bertentangan dengan `image.png`, ikuti `image.png`; bila bertentangan dengan aturan produk/offline, ikuti `agents.md` dan `prd.md`.

---

## 1. Arah Visual

TrackerF memakai bahasa desain **calm fintech**: hijau zamrud gelap, latar mint sangat pucat, kartu putih bersih, dan angka besar yang tegas.

Kata kunci:

- tenang, mahal, bersih, lapang
- hijau tua sebagai jangkar, bukan warna dekoratif
- putih dan mint sebagai kanvas
- ikon kategori berwarna lembut, bukan pelangi penuh
- sudut membulat, bayangan tipis, tanpa garis tebal

Prinsip:

1. **Satu aksi utama per layar.** Tombol hijau tua hanya untuk aksi paling penting.
2. **Data dulu, hiasan belakangan.** Nominal, kategori, dan waktu harus terbaca dalam sekali lihat.
3. **Kartu putih di atas kanvas mint.** Jangan menumpuk banyak kartu berwarna.
4. **Warna solid.** Tidak ada gradient pada tombol, FAB, chip, toggle, numpad, atau kartu yang bisa ditekan.
5. **Ruang kosong adalah bagian desain.** Jarak antar-blok minimal 20–24.

### Pemetaan referensi

| Layar Finora | Dipakai di TrackerF | Catatan |
|---|---|---|
| Onboarding "Take Control" | Opsional, di luar MVP | Hanya bahasa visual; tanpa login |
| Dashboard | Dashboard | Struktur utama diadopsi |
| Spending Analytics | Analitik | Bar chart + kategori teratas |
| Transactions | Riwayat Transaksi | Filter pill + grup tanggal |
| Budget | Tidak diadopsi | Fitur di luar `prd.md` |
| Financial Goals | Tidak diadopsi | Fitur di luar `prd.md` |
| Investments | Tidak diadopsi | Fitur di luar `prd.md` |
| Account | Akun | Profil lokal, tanpa logout |

Yang **tidak** boleh ditiru: nomor kartu, skor kesehatan finansial, data investasi, saldo palsu, copywriting Inggris, dan fitur yang tidak ada di PRD.

---

## 2. Warna

### 2.1 Warna inti

| Token | Hex | Pemakaian |
|---|---|---|
| `primary` | `#045C4A` | Tombol utama, segmen aktif, chip terpilih, ikon aktif |
| `primaryDeep` | `#025544` | Kartu saldo, kartu profil, snackbar |
| `primaryPressed` | `#034437` | State ditekan dari `primary` |
| `primarySoft` | `#DFF4ED` | Latar chip, track progress, latar lembut hijau |
| `primaryTint` | `#EAF7F2` | Lingkaran ikon, latar aksi cepat |
| `accent` | `#12B981` | Grafik, progress, indikator positif dekoratif |
| `background` | `#F5FAF8` | Latar semua layar |
| `surface` | `#FFFFFF` | Kartu, sheet, bottom nav, input |
| `surfaceMuted` | `#F0F7F4` | Track segmented, key numpad, field pasif |
| `onPrimary` | `#FFFFFF` | Teks/ikon di atas hijau tua |
| `onPrimaryMuted` | `#C9E5DC` | Teks sekunder di kartu hijau |
| `textPrimary` | `#11201B` | Judul, nominal, teks utama |
| `textSecondary` | `#5F736C` | Label, tanggal, catatan |
| `iconMuted` | `#7C8C86` | Ikon nonaktif dan dekoratif, bukan teks penting |
| `divider` | `#E4EFEA` | Garis pemisah tipis |
| `disabledBg` | `#DCE8E4` | Latar tombol nonaktif |
| `disabledFg` | `#7C8C86` | Teks/ikon tombol nonaktif |
| `shadow` | `#0D0A2A22` | Bayangan hijau-hitam 5% |

Kontras terverifikasi:

- putih di `primary` = 7.97:1
- `income` di putih = 5.27:1
- `expense` di putih = 5.21:1
- `textSecondary` di putih = 5.02:1
- `textSecondary` di `background` = 4.75:1

### 2.2 Warna status

| Token | Hex | Pemakaian |
|---|---|---|
| `income` | `#0A7B57` | Nominal pemasukan, delta positif |
| `incomeSoft` | `#DFF4ED` | Latar badge pemasukan |
| `expense` | `#C33C3C` | Total pengeluaran, aksi hapus, error |
| `expenseSoft` | `#FCECEC` | Latar badge pengeluaran/error |
| `warning` | `#B7791F` | Peringatan non-destruktif |
| `info` | `#2563EB` | Informasi netral |

Aturan nominal di daftar transaksi:

- Pemasukan: `+ Rp 1.200.000` dengan `income`.
- Pengeluaran: `− Rp 45.200` dengan `textPrimary`, mengikuti referensi.
- Total pengeluaran di kartu ringkasan boleh memakai `expense`.
- Jangan pernah hanya mengandalkan warna: selalu ada tanda `+` / `−` dan/atau label tipe.

### 2.3 Aksen kategori

Ikon kategori memakai pasangan **warna solid + latar lembut 10–12%**.

| Token | Hex | Latar lembut |
|---|---|---|
| `catGreen` | `#0A7B57` | `#E3F5EE` |
| `catBlue` | `#2563EB` | `#EAF1FD` |
| `catAmber` | `#B7791F` | `#FCF3E3` |
| `catRose` | `#C2426A` | `#FBECF1` |
| `catPurple` | `#7C5AC7` | `#F1ECFA` |
| `catOrange` | `#C05621` | `#FCEEE5` |
| `catCyan` | `#087E8B` | `#E5F5F7` |
| `catSlate` | `#5F736C` | `#EDF3F1` |

Alokasi kategori (maksimal 8 warna, ulangi secara berurutan): Makan, Transport, Belanja, Hiburan, Kesehatan, Pendidikan, Tagihan, Lainnya.

### 2.4 Aturan warna

1. Dilarang gradient pada elemen interaktif. Kartu saldo memakai `primaryDeep` solid.
2. Dilarang ungu `#8A2BE2` di mana pun. Semua ungu lama diganti hijau atau aksen kategori.
3. Hijau tua dipakai hemat: satu tombol utama, satu kartu penonjol, satu segmen aktif.
4. Jangan memakai merah sebagai latar kartu besar. Merah hanya untuk hapus/error/total pengeluaran.
5. Latar layar boleh memiliki *mint mist* dekoratif statis (radial sangat tipis di atas), tetapi tidak boleh menjadi gradient pada kontrol.
6. Teks di atas `primaryDeep` wajib `onPrimary` atau `onPrimaryMuted`, bukan abu-abu.

---

## 3. Tipografi

### Font

**Plus Jakarta Sans**, di-bundle sebagai aset:

```
assets/fonts/PlusJakartaSans-Regular.ttf      w400
assets/fonts/PlusJakartaSans-Medium.ttf       w500
assets/fonts/PlusJakartaSans-SemiBold.ttf     w600
assets/fonts/PlusJakartaSans-Bold.ttf         w700
assets/fonts/PlusJakartaSans-ExtraBold.ttf    w800
```

Jangan memakai `google_fonts` atau mengunduh font saat runtime. Fallback sistem hanya bila aset gagal dimuat.

### Skala

| Token | Ukuran / tinggi | Berat | Pemakaian |
|---|---|---|---|
| `displayAmount` | 40 / 48 | 800 | Nominal besar di layar input |
| `balance` | 32 / 40 | 800 | Saldo di kartu utama |
| `screenTitle` | 22 / 28 | 700 | Judul layar |
| `sectionTitle` | 16 / 22 | 700 | Judul seksi, "Transaksi Terbaru" |
| `cardTitle` | 15 / 20 | 600 | Nama kategori, judul baris |
| `amount` | 15 / 20 | 700 | Nominal di daftar transaksi |
| `body` | 14 / 22 | 400 | Teks umum |
| `bodyStrong` | 14 / 20 | 600 | Label penting, nilai filter |
| `caption` | 12 / 18 | 400 | Tanggal, sublabel, catatan |
| `label` | 11 / 14 | 600 | Label tab, label aksi cepat |
| `button` | 15 / 20 | 600 | Teks tombol |

Aturan:

- Semua nominal memakai `FontFeature.tabularFigures()` agar digit tidak bergeser.
- Tracking judul besar `-0.8`; tracking label `0.1`.
- Jangan memakai ALL CAPS untuk kalimat panjang. Label tab boleh sentence case.
- Nama kategori maksimal 1 baris dengan ellipsis; catatan maksimal 1 baris.
- Teks UI Bahasa Indonesia; nama kategori mengikuti data.

---

## 4. Layout, Grid, dan Jarak

Grid dasar 4 px:

`4 · 8 · 12 · 16 · 20 · 24 · 32 · 40`

| Konteks | Nilai |
|---|---|
| Padding horizontal layar | 20 |
| Padding kartu besar | 20 |
| Padding kartu kecil/baris | 14–16 |
| Jarak antar-kartu | 16 |
| Jarak antar-seksi | 24 |
| Jarak judul ke konten | 12 |
| Jarak ikon ke teks | 12–14 |
| Tinggi app bar | 56 |
| Tinggi bottom nav | 68 + safe area |
| Lebar maksimum konten | 560 (tablet) |

Aturan:

- Konten memakai `SafeArea`.
- Numpad menempel di bawah dan tidak ikut scroll; konten di atasnya boleh scroll.
- Di layar kecil, kartu saldo tidak boleh terpotong; nominal boleh mengecil satu langkah.
- Jangan memusatkan semua teks. Judul layar dan judul seksi rata kiri.

---

## 5. Bentuk, Bayangan, dan Elevasi

### Radius

| Elemen | Radius |
|---|---|
| Bottom sheet | 28 (atas) |
| Kartu saldo / kartu utama | 24 |
| Kartu biasa / grup transaksi | 20 |
| Kartu dalam / field / key numpad | 16 |
| Tile ikon kategori | 14 |
| Chip / pill / tombol / segmented | 999 |
| FAB | 999 (lingkaran) |
| Avatar | 999 |

### Bayangan

Kartu:

```dart
BoxShadow(
  color: Color(0x0D0A2A22),
  offset: Offset(0, 8),
  blurRadius: 24,
  spreadRadius: 0,
)
```

Bottom nav:

```dart
BoxShadow(
  color: Color(0x0D0A2A22),
  offset: Offset(0, -4),
  blurRadius: 18,
  spreadRadius: 0,
)
```

Aturan:

- Material elevation = 0. Bayangan hanya lewat `BoxShadow`.
- Jangan memakai border pada kartu; gunakan `divider` hanya untuk pemisah baris.
- Jangan memakai glassmorphism, blur latar, atau bayangan berwarna neon.
- Kartu hijau tidak memakai bayangan kuat; cukup warna solid.

---

## 6. Ikonografi

- Material Icons varian `_rounded` agar cocok dengan sudut membulat.
- Ukuran standar 24; di dalam chip 18; di tile kategori 22; ikon navigasi 22.
- Warna ikon mengikuti konteks: `primary`, `onPrimary`, atau warna kategori.
- Tile kategori: kotak 44×44 radius 14, latar warna kategori 12%, ikon solid.
- Avatar: foto lokal bila ada, jika tidak inisial pada lingkaran `primarySoft`.
- Ikon dekoratif wajib `ExcludeSemantics`; ikon aksi wajib punya `Semantics`/tooltip.
- `icon_code` di database tetap menyimpan `codePoint` Material.

---

## 7. Komponen

### 7.1 App bar

- Tinggi 56, latar transparan, tanpa bayangan, `centerTitle: false`.
- Kiri: tombol kembali 40×40 (ikon 24) atau judul layar.
- Judul 18–20 w700 `textPrimary`.
- Kanan: maksimal dua ikon aksi 40×40.
- Di layar tab (Dashboard, Riwayat, Analitik, Akun), app bar diganti header kustom.

### 7.2 Header sapaan (Dashboard)

- Avatar 44 di kiri.
- Dua baris: "Selamat pagi," (`caption`, secondary) dan "Fata" (`cardTitle` / 16 w700).
- Kanan: tombol lonceng 40×40 lingkaran `surface` dengan ikon `primary`; boleh tanpa notifikasi.
- Padding atas 8, bawah 16.
- Nama pengguna dummy dari konstanta, bukan data pribadi asli.

### 7.3 Kartu saldo (hero)

- Latar `primaryDeep` solid, radius 24, padding 20, lebar penuh.
- Dekorasi: dua lingkaran `onPrimary` opacity 6% di kanan atas, `ExcludeSemantics`.
- Baris atas: label "Saldo" 12 `onPrimaryMuted`, ikon mata 20 di kanan.
- Nominal: `balance` putih, maksimal 1 baris, auto-shrink bila perlu.
- Baris bawah: pill kiri `onPrimary` 10% berisi "Bulan ini" + delta (`+ Rp 320.500`, 12 w600), kanan teks "Diperbarui hari ini" 11 `onPrimaryMuted`.
- Jangan menampilkan nomor kartu, chip, atau "VISA".
- Bila saldo negatif, nominal tetap putih dan tanda `−` jelas; jangan mengubah latar jadi merah.

### 7.4 Aksi cepat

- Empat item horizontal, jarak 12, rata tengah.
- Lingkaran 48 `primaryTint`, ikon 22 `primary`.
- Label 11 w600 `textPrimary`, maksimal 1 baris.
- Isi: **Catat** (buka input), **Riwayat**, **Analitik**, **Akun**. Tidak ada transfer/dompet baru.
- State tekan: lingkaran menjadi `primarySoft`.

### 7.5 Judul seksi

- Kiri: `sectionTitle`.
- Kanan: "Lihat semua →" 12 w600 `primary`, area ketuk 48.
- Jarak bawah 12.

### 7.6 Grup transaksi

- Satu kartu putih radius 20 membungkus beberapa baris; bukan satu kartu per transaksi.
- Header tanggal di luar kartu: 12 w600 `textSecondary`, padding bawah 8.
- Baris tinggi minimal 64, padding horizontal 14, pemisah `divider` setebal 1 dengan inset kiri 68.
- Isi baris: tile ikon 44, teks nama 15 w600, subteks kategori/waktu 12 secondary, nominal di kanan.
- Nominal pemasukan `income` dengan `+`; pengeluaran `textPrimary` dengan `−`.
- Baris bisa ditekan: ripple `primarySoft`, buka detail.
- Maksimal 5 baris di Dashboard; "Lihat semua" membuka tab Riwayat.

### 7.7 Segmented pill

- Track `surfaceMuted`, radius 999, padding 4, tinggi 44.
- Segmen aktif `primary` solid, teks putih 13 w600.
- Segmen pasif transparan, teks `textSecondary` 13 w500.
- Animasi indicator 180 ms `easeOutCubic`.
- Dipakai untuk: Income/Expense, Semua/Pemasukan/Pengeluaran, Minggu/Bulan/Tahun.
- Jangan memakai switch atau checkbox untuk filter.

### 7.8 Chip kategori

- Horizontal scroll, tinggi 36, radius 999.
- Terpilih: latar `primary`, ikon dan teks putih.
- Tidak terpilih: latar `surface`, border `divider`, ikon warna kategori, teks `textPrimary`.
- Jarak antar-chip 8, padding horizontal 14.
- Akhir baris: chip "Semua" dengan ikon panah untuk membuka grid.

### 7.9 Tombol

| Jenis | Gaya |
|---|---|
| Primary | Pill, tinggi 52, `primary`, teks putih `button` |
| Secondary | Pill, tinggi 52, latar `primarySoft`, teks `primary` |
| Ghost | Teks `primary`, tanpa latar |
| Destructive | Pill, latar `expenseSoft`, teks `expense` |
| Disabled | Latar `disabledBg`, teks `disabledFg` |

- Lebar penuh untuk aksi utama di bawah layar.
- Efek tekan: warna `primaryPressed`, tanpa gradient.
- Tombol ikon minimal 44×44; target ketuk efektif 48×48.

### 7.10 Tile kategori (grid)

- Grid 4 kolom, jarak 12.
- Tile: kotak ikon 56×56 radius 18 dengan latar kategori 12%, ikon 26 warna kategori; nama 12 di bawah, maksimal 2 baris.
- Terpilih: border 2 `primary`, badge centang 18 `primary` di pojok kanan atas, latar ikon `primary`, ikon putih.
- Tekan tile langsung memilih dan kembali (sesuai alur PRD); tidak perlu tombol konfirmasi tambahan.

### 7.11 Custom numpad

- Panel bawah `surface`, radius atas 28, padding 16, `SafeArea`.
- Grid 3×4: `1–9`, `000`, `0`, backspace.
- Key tinggi 60, radius 16, latar `surfaceMuted`, tanpa border.
- Digit 22 w600 `textPrimary`; subteks alfabet 9 w500 `iconMuted` (opsional).
- Backspace ikon 22; long-press = hapus semua.
- Tombol simpan pill `primary` tinggi 52 di atas numpad.
- Numpad nonaktif tidak boleh memunculkan keyboard OS. Hanya field catatan yang boleh memakai keyboard OS.
- Widget mandiri `CustomNumpad` dengan callback; tidak tahu Provider.

### 7.12 Field input

- Tinggi 52, radius 16, latar `surface`/`surfaceMuted`, border 1 `divider`.
- Fokus: border 1.5 `primary`, tanpa glow.
- Label di atas 12 w600 secondary; placeholder 14 `iconMuted`.
- Field catatan memakai `maxLines: 1`, `textInputAction: done`.
- Field tanggal memakai baris yang bisa ditekan + ikon kalender, bukan dropdown.

### 7.13 Grafik batang (Analitik)

- Tinggi area 160, tanpa gridline horizontal.
- Batang 20 lebar, radius 6 atas, `primary`; batang lain `#C9E7DC`.
- Bulan terpilih memakai tooltip pill `primaryDeep` dengan teks putih 11.
- Label bulan 11 secondary di bawah.
- Baseline hanya `divider` 1.
- Animasi tumbuh 350 ms `easeOutCubic` dari bawah.
- Angka ringkasan: label 12 secondary, total 28 w800, delta 12 w600 (`income`/`expense`).

### 7.14 Daftar kategori teratas

- Baris: tile ikon 44, nama 14 w600, persentase 11 secondary, nominal 13 w700.
- Progress bar tinggi 6, radius 999, track `primarySoft`, fill warna kategori.
- Jarak baris 16.
- Urut dari nominal terbesar.

### 7.15 Bottom navigation + FAB

- Bar putih tinggi 68 + safe area, tanpa border atas, shadow lembut ke atas.
- Empat tab: **Home**, **Riwayat**, **Analitik**, **Akun**.
- Tab aktif: ikon 22 `primary`, label 10 w600 `primary`.
- Tab pasif: ikon dan label `iconMuted`.
- FAB 58, `primary`, ikon `+` putih 30, shadow `0 8 20` opacity 18%, posisi tengah menonjol 14 px di atas bar.
- Susunan: 2 tab kiri, ruang FAB 72, 2 tab kanan.
- FAB membuka layar tambah dengan tipe default Expense.
- Jangan memakai gradient, border tebal, atau label FAB.

### 7.16 Empty state

- Lingkaran 72 `primaryTint`, ikon 32 `primary`.
- Judul 16 w700, deskripsi 13 secondary, rata tengah.
- Contoh: "Belum ada transaksi" / "Ketuk + untuk mencatat pengeluaran pertamamu."
- Tombol secondary opsional.
- Empty state tetap berada di dalam layout normal, bukan halaman terpisah.

### 7.17 Snackbar dan dialog

- Snackbar: latar `primaryDeep`, teks putih 13, radius 14, floating, margin 16, durasi 1.5–2 dtk.
- Dialog: `surface`, radius 24, padding 24, judul 18 w700, pesan 14 secondary.
- Aksi hapus: tombol destructive; aksi batal: ghost.
- Scrim `#02251E` 40%.

### 7.18 Kartu akun

- Profil: kartu putih radius 20, avatar 56, nama 16 w700, email 12 secondary, ikon pengaturan di kanan.
- Kartu status lokal: `primaryDeep`, radius 20, ikon shield 28, judul 16 w700 putih, subteks 12 `onPrimary` 70%, badge "100% offline" 11.
- Menu: kartu putih radius 20, baris 56, ikon 22 `primary`, label 14, chevron 20 `iconMuted`, divider inset 52.
- Tidak ada "Log out"; aplikasi tidak punya akun cloud.

---

## 8. Spesifikasi Layar

### 8.1 Dashboard

Urutan dari atas:

1. Header sapaan + avatar + lonceng.
2. Kartu saldo hijau tua.
3. Aksi cepat 4 item.
4. Judul "Transaksi Terbaru" + "Lihat semua".
5. Grup transaksi (maksimal 5) atau empty state.
6. Bottom navigation + FAB.

Aturan:

- Saldo dihitung dari provider; jangan pernah menyimpan saldo sebagai kolom.
- Setelah transaksi ditambah/diubah/dihapus, kartu saldo dan daftar langsung berubah.
- Jangan menaruh chart di Dashboard; chart milik tab Analitik.

### 8.2 Riwayat Transaksi

1. Header "Transaksi" + ikon pencarian dan filter.
2. Segmented pill: Semua / Pemasukan / Pengeluaran.
3. Daftar dikelompokkan per tanggal: "Hari Ini", "Kemarin", lalu `28 Nov 2026`.
4. Setiap grup berupa satu kartu putih berisi baris-baris.
5. Ketuk baris membuka detail; hapus lewat dialog konfirmasi.
6. Bottom navigation + FAB.

- Filter tidak boleh menghapus konteks tanggal.
- Saat kosong, tampilkan empty state yang sesuai filter.
- Jangan memakai tabel atau garis kolom.

### 8.3 Analitik

1. Header "Analitik" + ikon kalender.
2. Segmented pill: Minggu / Bulan / Tahun (default Bulan).
3. Ringkasan total pengeluaran + delta dibanding periode sebelumnya.
4. Kartu bar chart 6 periode.
5. "Kategori Teratas" + daftar progress.
6. Bottom navigation.

- Angka dan chart berasal dari transaksi nyata.
- Jika belum ada data, tampilkan empty state, bukan chart nol palsu.
- Warna batang mengikuti `primary`; bukan warna acak per bulan.

### 8.4 Tambah Transaksi

Dari atas ke bawah:

1. App bar: tombol tutup kiri, judul "Tambah Transaksi".
2. Segmented pill: Pengeluaran / Pemasukan (default Pengeluaran).
3. Nominal besar di tengah: "Rp" 20 secondary + angka `displayAmount`.
4. Chip kategori horizontal + "Semua".
5. Baris tanggal dan catatan.
6. Tombol simpan pill lebar penuh.
7. Custom numpad menempel bawah.

Aturan:

- Keyboard OS dilarang untuk nominal.
- Nominal diformat ribuan langsung saat mengetik.
- Tombol simpan nonaktif sampai nominal > 0 dan kategori dipilih.
- Ganti tipe transaksi mengganti daftar kategori.
- Setelah simpan: tutup layar, tampilkan snackbar "Transaksi tersimpan".
- Layar ini tidak memakai bottom navigation.

### 8.5 Pilih Kategori

1. App bar: kembali + "Pilih Kategori".
2. Grid 4 kolom sesuai tipe aktif.
3. Tile terpilih memiliki border dan badge centang.
4. Ketuk tile langsung kembali ke layar input dengan kategori terpilih.

- Tidak ada pencarian di MVP.
- Tidak ada tombol simpan di layar ini.

### 8.6 Akun

1. Header "Akun" + ikon pengaturan.
2. Kartu profil lokal (avatar, nama dummy, info).
3. Kartu `primaryDeep` "Data aman di perangkat" + "100% offline".
4. Kartu menu: Tentang Aplikasi, Versi, Backup & Restore (jika disetujui), Hapus Semua Data (destruktif).
5. Bottom navigation.

- Tidak ada login, logout, sinkronisasi, atau notifikasi push.
- Menu yang belum ada fiturnya tidak boleh ditampilkan sebagai tombol mati.

### 8.7 Onboarding (opsional, di luar MVP)

- Hanya boleh dibuat jika fitur disetujui.
- Ilustrasi lokal full-bleed, judul 32 w800 dua baris, body 14, tombol pill "Mulai".
- Tanpa "Sign in" dan tanpa akun.
- Visual boleh mengikuti layar pertama Finora, tetapi copy dan fitur harus milik TrackerF.

---

## 9. Motion

| Interaksi | Durasi | Kurva |
|---|---|---|
| Tekan tombol/tile | 100–120 ms | `easeOut` |
| Ganti segmen | 180 ms | `easeOutCubic` |
| Ganti tab | 180 ms | `easeInOut` |
| Buka layar | 240–280 ms | `easeOutCubic` |
| Tutup layar | 200 ms | `easeIn` |
| Bar chart tumbuh | 350 ms | `easeOutCubic` |
| Snackbar | 200 ms | `easeOut` |

- Transisi halaman: fade + geser vertikal 12 px, bukan slide horizontal penuh.
- Tekan kartu: opacity 0.92 atau scale 0.985, bukan animasi memantul.
- Hormati `MediaQuery.disableAnimations`; matikan chart dan transisi bila aktif.
- Tidak ada shimmer, parallax, atau animasi loop.

---

## 10. Aksesibilitas

- Kontras teks minimal WCAG AA (4.5:1 teks normal, 3:1 teks besar).
- Jangan memakai `iconMuted` untuk teks penting.
- Target ketuk minimal 48×48; jarak antar-target minimal 8.
- Semua tombol ikon punya `tooltip` dan `Semantics` label Bahasa Indonesia.
- Status pemasukan/pengeluaran dibaca pembaca layar: "Pemasukan, Rp 1.200.000".
- Dukung text scale sampai 1.3 tanpa overflow; nominal boleh auto-shrink.
- Fokus keyboard terlihat (border `primary` 2 px).
- Jangan menyampaikan status hanya lewat warna.
- Chart wajib punya ringkasan teks/semantics, bukan hanya grafik.

---

## 11. Copywriting

- Bahasa Indonesia, sentence case, tanpa titik di label pendek.
- Sapaan: "Halo, Fata" atau "Selamat pagi".
- Nominal: `Rp 1.250.000` (spasi setelah Rp, titik ribuan).
- Tanggal: `28 Nov 2026`; relatif: `Hari Ini`, `Kemarin`.
- Tombol: "Simpan", "Tambah", "Lihat semua", "Hapus".
- Empty state: singkat dan memberi aksi, bukan melarang.
- Hindari istilah Inggris di UI: "Expense" → "Pengeluaran", "Income" → "Pemasukan", "Analytics" → "Analitik".
- Jangan memakai copy manis berlebihan atau emoji di teks utama.

---

## 12. Implementasi Flutter

### File token

| File | Isi |
|---|---|
| `lib/core/theme/app_colors.dart` | Semua warna, aksen kategori, shadow |
| `lib/core/theme/app_text_styles.dart` | Skala tipografi |
| `lib/core/theme/app_theme.dart` | ThemeData, tombol, app bar, card, input, snackbar, sheet |
| `pubspec.yaml` | Deklarasi `assets/fonts/` |

### ThemeData wajib

```dart
scaffoldBackgroundColor: AppColors.background,
fontFamily: 'PlusJakartaSans',
appBarTheme: AppBarTheme(
  backgroundColor: Colors.transparent,
  elevation: 0,
  centerTitle: false,
  scrolledUnderElevation: 0,
),
cardTheme: CardTheme(
  color: AppColors.surface,
  elevation: 0,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
),
elevatedButtonTheme: ElevatedButtonThemeData(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.onPrimary,
    elevation: 0,
    minimumSize: const Size(double.infinity, 52),
    shape: const StadiumBorder(),
  ),
),
```

- `ColorScheme.light` memakai `primary`, `onPrimary`, `surface`, `error`.
- `dividerTheme` memakai `AppColors.divider`.
- `snackBarTheme` memakai `primaryDeep`, radius 14, floating.
- `bottomSheetTheme` radius atas 28, latar `surface`.
- `progressIndicatorTheme` memakai `primary` dan `primarySoft`.
- Widget tidak boleh memakai `Colors.green`, `Colors.grey`, atau hex langsung.
- Nama token dipertahankan agar perubahan kode minimal.
- Warna kategori di database lama perlu migrasi/reseed bila disetujui; jangan ubah data pengguna diam-diam.

---

## 13. Checklist Desain

- [ ] Tidak ada ungu `#8A2BE2` tersisa.
- [ ] Latar `#F5FAF8`, kartu putih, kartu saldo `#025544` solid.
- [ ] Semua warna berasal dari `AppColors`; tidak ada hex di widget.
- [ ] Semua ukuran/radius dari token; tidak ada angka ajaib.
- [ ] Plus Jakarta Sans di-bundle di `assets/fonts/`, bukan diunduh.
- [ ] Tidak ada gradient pada tombol, FAB, chip, toggle, atau numpad.
- [ ] Kartu saldo memakai teks putih dan dekorasi lingkaran halus.
- [ ] Daftar transaksi berupa grup dalam satu kartu per tanggal.
- [ ] Segmented pill dipakai untuk tipe, filter, dan periode.
- [ ] Numpad kustom untuk nominal; keyboard OS tidak muncul.
- [ ] Tombol simpan nonaktif sampai nominal dan kategori valid.
- [ ] Income memakai `+` dan hijau; expense memakai `−` dan teks utama.
- [ ] Target ketuk minimal 48 px.
- [ ] Kontras teks minimal AA.
- [ ] Bottom nav 4 tab + FAB tengah, bukan 5 tab Finora.
- [ ] Tidak ada fitur budget/goals/investments yang ditambahkan.
- [ ] `flutter analyze` bersih dan test lulus.

---

## 14. Riwayat Perubahan

| Versi | Perubahan |
|---|---|
| 1.0 | Arah ungu `#8A2BE2`, kartu putih, nav 3 tab |
| 2.0 | Rombak ke emerald `#045C4A` / `#025544`, kanvas mint, tipografi Plus Jakarta Sans, kartu saldo gelap, daftar grup, segmented pill, nav 4 tab + FAB, mengacu `image.png` |