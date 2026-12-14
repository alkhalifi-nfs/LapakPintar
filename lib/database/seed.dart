import '../models/produk.dart';
import '../repositories/penjualan_repository.dart';
import '../repositories/produk_repository.dart';
import 'db_helper.dart';

/// Data contoh untuk demo dan screenshot. Hanya dipakai jika aplikasi
/// dijalankan dengan `--dart-define=SEED=true` dan tabel produk masih kosong.
Future<void> seedDataContoh(DbHelper db, {DateTime? now}) async {
  final produkRepo = ProdukRepository(db);
  if ((await produkRepo.getAll()).isNotEmpty) return;
  final jualRepo = PenjualanRepository(db);
  final n = now ?? DateTime.now();

  const daftar = [
    Produk(nama: 'Indomie Goreng', kategori: 'Makanan', satuan: 'bungkus', harga: 3500, stok: 80, stokMinimum: 10),
    Produk(nama: 'Roti Cokelat', kategori: 'Makanan', satuan: 'pcs', harga: 5000, stok: 20, stokMinimum: 5),
    Produk(nama: 'Keripik Singkong', kategori: 'Makanan', satuan: 'bungkus', harga: 10000, stok: 15, stokMinimum: 5),
    Produk(nama: 'Air Mineral 600ml', kategori: 'Minuman', satuan: 'botol', harga: 4000, stok: 60, stokMinimum: 12),
    Produk(nama: 'Teh Botol', kategori: 'Minuman', satuan: 'botol', harga: 5000, stok: 30, stokMinimum: 6),
    Produk(nama: 'Kopi Sachet', kategori: 'Minuman', satuan: 'bungkus', harga: 2000, stok: 50, stokMinimum: 10),
    Produk(nama: 'Beras Premium', kategori: 'Sembako', satuan: 'kg', harga: 14000, stok: 40, stokMinimum: 10),
    Produk(nama: 'Gula Pasir', kategori: 'Sembako', satuan: 'kg', harga: 17000, stok: 14, stokMinimum: 5),
    Produk(nama: 'Minyak Goreng 1L', kategori: 'Sembako', satuan: 'liter', harga: 19000, stok: 10, stokMinimum: 4),
    Produk(nama: 'Telur Ayam', kategori: 'Sembako', satuan: 'kg', harga: 29000, stok: 12, stokMinimum: 3),
    Produk(nama: 'Sabun Mandi', kategori: 'Kebutuhan Rumah', satuan: 'pcs', harga: 4500, stok: 24, stokMinimum: 5),
    Produk(nama: 'Deterjen Sachet', kategori: 'Kebutuhan Rumah', satuan: 'bungkus', harga: 1500, stok: 40, stokMinimum: 10),
    Produk(nama: 'Korek Api', kategori: 'Lainnya', satuan: 'pcs', harga: 2000, stok: 8, stokMinimum: 5),
    Produk(nama: 'Baterai AA', kategori: 'Lainnya', satuan: 'pcs', harga: 6000, stok: 4, stokMinimum: 3),
  ];
  final id = <String, int>{};
  for (final p in daftar) {
    id[p.nama] = await produkRepo.insert(p);
  }

  // (hari ke belakang, jam, menit, produk, jumlah)
  const penjualan = [
    (6, 8, 10, 'Indomie Goreng', 5), (6, 10, 30, 'Air Mineral 600ml', 4), (6, 16, 5, 'Beras Premium', 3),
    (5, 7, 45, 'Kopi Sachet', 6), (5, 12, 20, 'Teh Botol', 3), (5, 18, 40, 'Indomie Goreng', 4),
    (5, 19, 15, 'Telur Ayam', 2),
    (4, 9, 0, 'Gula Pasir', 2), (4, 13, 25, 'Roti Cokelat', 4), (4, 17, 50, 'Sabun Mandi', 3),
    (3, 8, 35, 'Indomie Goreng', 8), (3, 11, 10, 'Minyak Goreng 1L', 2), (3, 15, 45, 'Air Mineral 600ml', 6),
    (3, 20, 0, 'Keripik Singkong', 3),
    (2, 7, 20, 'Kopi Sachet', 8), (2, 12, 0, 'Beras Premium', 5), (2, 16, 30, 'Deterjen Sachet', 6),
    (1, 9, 15, 'Indomie Goreng', 6), (1, 11, 40, 'Teh Botol', 5), (1, 14, 5, 'Telur Ayam', 3),
    (1, 18, 25, 'Gula Pasir', 3), (1, 19, 50, 'Korek Api', 3),
    (0, 7, 30, 'Indomie Goreng', 4), (0, 8, 15, 'Air Mineral 600ml', 5), (0, 9, 40, 'Minyak Goreng 1L', 4),
    (0, 10, 5, 'Baterai AA', 4), (0, 10, 50, 'Roti Cokelat', 3), (0, 11, 20, 'Telur Ayam', 4),
  ];
  for (final (h, jam, menit, nama, jumlah) in penjualan) {
    var w = DateTime(n.year, n.month, n.day - h, jam, menit);
    if (w.isAfter(n)) w = n.subtract(Duration(minutes: penjualan.length));
    try {
      await jualRepo.catat(produkId: id[nama]!, jumlah: jumlah, waktu: w);
    } on StokTidakCukupException {
      // abaikan; data contoh saja
    }
  }
}
