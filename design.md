# DESIGN — TrackerF

Panduan desain UI/UX untuk TrackerF. Semua nilai di bawah harus diimplementasikan sebagai token di `lib/core/theme/` dan dipakai lewat tema, bukan di-hardcode di widget.

Item bertanda **(usulan)** adalah tambahan yang belum ada di ringkasan awal dan bisa diubah.

---

## 1. Prinsip Desain

- **Vibe:** clean, modern, bergaya SaaS.
- **Tegas dan fungsional:** warna solid, tanpa gradient pada elemen interaktif.
- **Cepat:** input nominal dengan custom numpad, tanpa keyboard OS.
- **Ringan secara visual:** banyak ruang kosong, kartu putih di atas latar abu terang.

## 2. Color Palette

### Warna inti
| Token | Hex | Pemakaian |
|---|---|---|
| `primary` | `#8A2BE2` | Tombol utama, FAB, toggle aktif, chip terpilih, ikon aktif |
| `background` | `#F8F9FA` | Latar semua layar |
| `surface` | `#FFFFFF` | Kartu, sheet, bottom nav |

### Warna pendukung (usulan)
| Token | Hex | Pemakaian |
|---|---|---|
| `onPrimary` | `#FFFFFF` | Teks/ikon di atas warna primer |
| `textPrimary` | `#1A1A2E` | Judul dan angka utama |
| `textSecondary` | `#6B7280` | Label, catatan, teks pendukung |
| `divider` | `#E5E7EB` | Garis pemisah, border tipis |
| `primarySoft` | `#F3E8FD` | Latar chip/ikon tidak aktif bernuansa ungu (warna solid, bukan gradient) |
| `income` | `#16A34A` | Nominal dan indikator pemasukan |
| `expense` | `#E11D48` | Nominal dan indikator pengeluaran |
| `disabled` | `#D1D5DB` | Tombol/elemen nonaktif |

### Aturan warna
1. **Dilarang gradient** pada elemen interaktif (tombol, FAB, chip, toggle, numpad).
2. Ungu primer dipakai hemat agar tetap menjadi penanda aksi utama.
3. Jangan mengandalkan warna saja untuk membedakan income/expense; sertakan tanda `+` / `−` dan label.

## 3. Tipografi (usulan)

Font: **Inter** atau **Poppins**, di-bundle sebagai aset (aplikasi offline, jangan pakai `google_fonts` yang mengunduh saat runtime).

| Gaya | Ukuran | Berat | Pemakaian |
|---|---|---|---|
| `displayAmount` | 40 | Bold | Nominal besar di layar input |
| `balance` | 32 | Bold | Saldo di Dashboard |
| `titleLarge` | 20 | SemiBold | Judul layar |
| `titleMedium` | 16 | SemiBold | Judul kartu, nama kategori |
| `body` | 14 | Regular | Teks umum, catatan |
| `caption` | 12 | Regular | Tanggal, label kecil |
| `button` | 16 | SemiBold | Teks tombol |

## 4. Bentuk, Jarak, dan Bayangan

### Radius
| Elemen | Radius |
|---|---|
| Kartu utama, sheet | 24 px |
| Kartu kecil, input, tombol | 16 px |
| Chip | 999 (pill) |
| FAB | Lingkaran penuh |

### Bayangan (soft shadow)
- Warna: hitam dengan opasitas sekitar 6–8%.
- Offset `(0, 4)`, blur sekitar 16–20, spread 0.
- Dipakai pada kartu putih dan bottom nav; jangan dipakai berlebihan.

### Jarak (grid 4 px)
`4 · 8 · 12 · 16 · 20 · 24 · 32`
- Padding horizontal layar: 20.
- Jarak antar kartu: 16.
- Padding dalam kartu: 16–20.

### Ukuran sentuh
Target ketuk minimal 48 × 48 px.

## 5. Komponen

### 5.1 Bottom Navigation + FAB
- Latar `surface`, bayangan lembut ke atas.
- Tab (usulan): Home (Dashboard), History, Account; FAB di tengah.
- **FAB:** lingkaran solid ungu `#8A2BE2`, ikon `+` putih, diameter sekitar 56–64, sedikit menonjol dari bar. Tanpa gradient.
- Tab aktif: ikon dan label berwarna `primary`; tidak aktif: `textSecondary`.

### 5.2 Toggle Income / Expense
- Segmented control pill di bagian atas layar input.
- Segmen aktif: latar `primary`, teks putih. Tidak aktif: latar transparan, teks `textSecondary`.
- Mengganti segmen mengganti daftar kategori yang tampil.

### 5.3 Custom Numpad
- Letaknya menempel di bagian bawah layar; **keyboard OS tidak boleh muncul**.
- Grid 3 kolom × 4 baris: `1–9`, `000` (atau `,`), `0`, `⌫`.
- Tombol datar solid (latar `surface` atau `primarySoft`), angka `titleLarge`, radius 16, area ketuk besar.
- Tombol simpan (centang) berwarna solid `primary`; nonaktif memakai `disabled`.
- Efek tekan: ripple halus atau perubahan warna solid, bukan gradient.
- Widget mandiri (`CustomNumpad`) dengan callback `onKeyTap`.

### 5.4 Tampilan Nominal
- Di tengah atas layar input, ukuran `displayAmount`, awalan `Rp`.
- Teks nominal berwarna `income` atau `expense` sesuai tipe, atau `textPrimary` bila ingin netral (pilih satu dan konsisten).
- Diformat dengan pemisah ribuan secara langsung saat mengetik.

### 5.5 Chip Kategori (horizontal)
- Baris yang bisa di-scroll horizontal, tinggi sekitar 40.
- Terpilih: latar `primary`, teks/ikon putih. Tidak terpilih: latar `surface` dengan border `divider`, atau `primarySoft`.
- Ujung baris menyediakan aksi "Lihat semua" yang membuka layar Select Category.

### 5.6 Kartu Saldo (Dashboard)
- Kartu putih radius 24 dengan soft shadow.
- Isi: label "Saldo", nilai saldo (`balance`), dan dua baris/kolom kecil untuk Income dan Expense dengan ikon panah.
- Kartu **tidak** memakai gradient; boleh memakai latar `primary` solid dengan teks putih bila ingin menonjol.

### 5.7 Item Transaksi
- Baris pada kartu putih: ikon kategori dalam lingkaran `primarySoft`, nama kategori + catatan (caption), nominal di kanan.
- Nominal income: `income` dengan awalan `+`; expense: `expense` dengan awalan `−`.
- Dikelompokkan per tanggal dengan header `caption`.

### 5.8 Grid Kategori (Select Category)
- Grid **4 kolom**, jarak 12–16.
- Setiap sel: ikon dalam lingkaran/rounded-square `primarySoft` dan nama di bawahnya (`caption`).
- Terpilih: latar lingkaran berubah menjadi `primary` dengan ikon putih.

### 5.9 Empty State
- Ikon sederhana + teks singkat, mis. "Belum ada transaksi. Ketuk + untuk mencatat."

## 6. Spesifikasi Layar

### 6.1 Dashboard
1. AppBar sederhana: sapaan/nama (dummy) dan judul.
2. Kartu saldo.
3. Judul "Transaksi Terbaru" dengan tautan "Lihat semua".
4. Daftar transaksi.
5. Bottom navigation + FAB.

### 6.2 Add Transaction (Main Input)
Dari atas ke bawah:
1. AppBar dengan tombol kembali dan judul.
2. Toggle Income / Expense.
3. Nominal besar.
4. Chip kategori horizontal.
5. Baris tanggal dan catatan (catatan memakai field teks; hanya ini yang boleh memunculkan keyboard OS).
6. Custom numpad menempel di bawah, dengan tombol simpan.

### 6.3 Select Category
- AppBar dengan judul "Pilih Kategori".
- Grid 4 kolom sesuai tipe transaksi aktif.
- Memilih kategori langsung kembali ke layar input.

### 6.4 Account
- Avatar lokal (inisial), nama dan info akun dummy.
- Daftar pengaturan dalam kartu putih (mis. tentang aplikasi, versi).
- Tidak ada login atau sinkronisasi.

## 7. Ikonografi
- Material Icons (bawaan Flutter) agar tetap ringan dan offline.
- Satu gaya (outlined atau rounded) di seluruh aplikasi.
- Ukuran: 24 px standar, 20 px di dalam chip.
- `icon_code` di database menyimpan `codePoint` ikon Material.

## 8. Interaksi & Animasi (usulan)
- Transisi layar standar Material, durasi 200–300 ms.
- Perubahan angka saldo boleh memakai animasi halus ringan (opsional).
- Umpan balik ketuk berupa ripple; tanpa animasi berat.
- Setelah simpan: tutup layar input dan tampilkan SnackBar singkat "Transaksi tersimpan".

## 9. Aksesibilitas
- Kontras teks terhadap latar minimal WCAG AA.
- Beri `Semantics`/tooltip pada tombol ikon (FAB, hapus, kembali).
- Dukung ukuran teks sistem yang lebih besar tanpa merusak tata letak.

## 10. Checklist Desain
- [ ] Semua warna berasal dari `AppColors`.
- [ ] Tidak ada gradient pada elemen interaktif.
- [ ] Radius kartu 16–24 dan soft shadow konsisten.
- [ ] Custom numpad dipakai untuk nominal; keyboard OS tidak muncul.
- [ ] Income dan expense dibedakan oleh warna **dan** tanda `+` / `−`.
- [ ] Target ketuk minimal 48 px.
- [ ] Font di-bundle sebagai aset (tanpa unduhan runtime).
