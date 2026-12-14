<p align="center"><img src="docs/logo.png" width="110" alt="Logo LapakPintar"></p>

<h1 align="center">LapakPintar</h1>
<p align="center">Aplikasi Android pencatatan stok dan penjualan untuk warung dan UMKM kecil.<br>
Final Project (EAS) Pemrograman Perangkat Bergerak — Flutter.</p>

## Tentang aplikasi

Banyak pemilik warung masih mencatat stok dan penjualan di buku tulis, sehingga barang sering habis
tanpa disadari dan omzet harian hanya dikira-kira. **LapakPintar** menjadi buku catatan digital warung:
setiap penjualan langsung mengurangi stok, produk yang hampir habis diberi peringatan, dan omzet serta
produk terlaris tampil jelas. Semua data tersimpan di HP (SQLite), tanpa internet.

## Fitur

- **Dashboard**: omzet & jumlah transaksi hari ini, jumlah produk, daftar stok menipis, 5 penjualan terakhir
- **Kelola produk (CRUD)**: tambah, lihat detail, edit, hapus (dengan konfirmasi), dan tambah stok
- **Pencarian real-time** dan filter kategori / stok menipis
- **Catat penjualan**: pilih produk, atur jumlah dengan tombol − / +, total otomatis; stok berkurang otomatis
- **Riwayat penjualan** per tanggal dengan filter periode dan pembatalan (stok dikembalikan)
- **Peringatan stok**: label Aman / Menipis / Habis dan **notifikasi lokal** saat stok menipis
- **Laporan**: omzet, transaksi, barang terjual per periode, **grafik omzet 7 hari**, dan 5 produk terlaris
- **Dark mode** yang tersimpan

## Tangkapan layar

| Dashboard | Produk | Detail | Catat Penjualan |
|---|---|---|---|
| ![](docs/screenshots/01_dashboard.png) | ![](docs/screenshots/02_produk.png) | ![](docs/screenshots/04_detail.png) | ![](docs/screenshots/05_catat_penjualan.png) |

| Riwayat | Laporan | Validasi Form | Tema Gelap |
|---|---|---|---|
| ![](docs/screenshots/06_riwayat.png) | ![](docs/screenshots/07_laporan.png) | ![](docs/screenshots/03c_form_validasi.png) | ![](docs/screenshots/09_dark_dashboard.png) |

## Teknologi

| Teknologi | Fungsi |
|---|---|
| Flutter + Dart, Material 3 | Framework, UI tema terang & gelap |
| sqflite + path | Database SQLite lokal `lapak_pintar.db` |
| provider | State management (`ChangeNotifierProvider`, `Consumer`) |
| intl | Format Rupiah dan tanggal Indonesia |
| fl_chart | Grafik batang omzet 7 hari |
| flutter_local_notifications | Notifikasi stok menipis |
| shared_preferences | Menyimpan pilihan tema |

## Arsitektur

Alur data: **model → repository → provider → halaman**. Halaman tidak pernah memanggil database langsung.

```
lib/
  main.dart                 inisialisasi DB, provider, notifikasi
  models/                   produk, penjualan, periode, laporan
  database/                 db_helper (buat tabel), seed (data contoh)
  repositories/             produk_repository, penjualan_repository (semua query SQL)
  providers/                produk_provider, penjualan_provider, theme_provider
  services/                 notifikasi_service
  pages/                    home_shell + 7 halaman
  widgets/                  kartu_produk, kartu_ringkasan, label_stok, ikon_kategori
  utils/                    format (Rupiah, tanggal), konstanta, segarkan
```

Database berisi tabel `produk` dan `penjualan` (one-to-many). Mencatat dan membatalkan penjualan
memakai `db.transaction()` sehingga riwayat dan stok selalu konsisten. Laporan dihitung dengan
`SUM`, `COUNT`, dan `GROUP BY` langsung di SQLite.

## Menjalankan

```bash
flutter pub get
flutter run                              # data kosong
flutter run --dart-define=SEED=true      # dengan data contoh untuk demo
flutter test                             # 29 tes otomatis
flutter build apk --release              # build APK
```

Hasil pengujian lengkap (TC-01 s.d. TC-16): [docs/hasil_pengujian.md](docs/hasil_pengujian.md).
