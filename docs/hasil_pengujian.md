# Hasil Pengujian LapakPintar

Pengujian dilakukan pada 14 Desember 2026 di emulator Android (Medium Phone, Android 16, 1080×2400)
memakai APK rilis, ditambah 29 tes otomatis (`flutter test`).

## Skenario uji (TC-01 s.d. TC-16)

| ID | Skenario | Hasil yang diharapkan | Hasil | Cara uji |
|---|---|---|---|---|
| TC-01 | Membuka aplikasi pertama kali | Dashboard tampil dengan angka 0, tanpa error | Lulus | Manual (APK bersih) |
| TC-02 | Tambah produk dengan data valid | Produk muncul di daftar produk | Lulus | Manual + tes otomatis |
| TC-03 | Tambah produk dengan nama kosong | Pesan validasi muncul, data tidak tersimpan | Lulus | Manual + widget test |
| TC-04 | Isi harga 0 atau negatif | Data ditolak | Lulus | Widget test (input hanya menerima angka) |
| TC-05 | Edit harga produk | Harga baru tampil; riwayat lama tetap memakai harga lama | Lulus | Tes otomatis |
| TC-06 | Tambah stok 10 pada produk berstok 3 | Stok menjadi 13 | Lulus | Manual (Telur Ayam 3 → 13) + tes otomatis |
| TC-07 | Hapus produk, lalu pilih Batal | Produk tetap ada | Lulus | Manual |
| TC-08 | Ketik "indo" di pencarian | Hanya produk yang namanya cocok yang tampil | Lulus | Manual + tes otomatis |
| TC-09 | Pilih filter Stok Menipis | Hanya produk dengan stok ≤ batas minimum | Lulus | Manual + tes otomatis |
| TC-10 | Catat penjualan 2 pcs seharga Rp 3.500 | Total Rp 7.000, stok berkurang 2, omzet bertambah Rp 7.000 | Lulus | Tes otomatis + manual |
| TC-11 | Isi jumlah penjualan melebihi stok | Penjualan ditolak dengan pesan | Lulus | Manual (tombol + berhenti di batas stok) + tes otomatis |
| TC-12 | Stok turun sampai ≤ batas minimum | Label Menipis tampil dan notifikasi muncul | Lulus | Manual (Korek Api, Kopi Sachet) |
| TC-13 | Batalkan sebuah penjualan | Penjualan terhapus dan stok kembali | Lulus | Manual + tes otomatis |
| TC-14 | Buka laporan periode 7 hari | Omzet = jumlah total penjualan 7 hari terakhir | Lulus | Tes otomatis |
| TC-15 | Tutup lalu buka lagi aplikasi | Semua data tetap ada | Lulus | Manual (force stop lalu buka) |
| TC-16 | Ganti ke tema gelap | Semua halaman tampil dalam tema gelap | Lulus | Manual |

## Tes otomatis

`flutter test` → **29 tes lulus**:
- `test/utils_test.dart`: format Rupiah, validasi angka (huruf, titik, angka terlalu besar ditolak)
- `test/models_test.dart`: status stok, konversi map, awal periode
- `test/produk_repository_test.dart`: CRUD, pencarian aman dari karakter `'` dan `%`, filter, tambah stok, hapus
- `test/penjualan_repository_test.dart`: catat dalam transaksi, stok kurang, pembatalan, laporan, batas "hari ini"
- `test/providers_test.dart`: filter di provider, omzet & notifikasi setelah penjualan, skala grafik
- `test/widgets/produk_form_test.dart`: validasi form

## Bug yang ditemukan dan diperbaiki

| No | Masalah | Perbaikan |
|---|---|---|
| 1 | Build APK gagal: `flutter_local_notifications` butuh compileSdk 37 | `compileSdk = 37` dan core library desugaring diaktifkan |
| 2 | Label sumbu Y grafik terpotong ("318r b") | Skala dibulatkan ke angka rapi (100rb, 200rb, …) dan ruang label diperlebar |
| 3 | Pesan validasi stok terpotong di layar sempit | Pesan dipersingkat ("Stok wajib diisi", "Harus angka ≥ 0") |
| 4 | Keyboard tetap terbuka saat memilih filter | Keyboard ditutup saat mengetuk di luar kolom atau memilih filter |
| 5 | Panel bawah Catat Penjualan tidak selebar layar saat belum memilih produk | Panel dibuat selebar layar |
