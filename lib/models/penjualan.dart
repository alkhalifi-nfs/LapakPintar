/// Model tabel `penjualan`. Nama dan harga disalin saat terjual
/// agar riwayat tidak berubah ketika produk diedit atau dihapus.
class Penjualan {
  final int? id;
  final int? produkId;
  final String namaProduk;
  final int hargaSatuan;
  final int jumlah;
  final int totalHarga;
  final DateTime tanggal;

  const Penjualan({
    this.id,
    required this.produkId,
    required this.namaProduk,
    required this.hargaSatuan,
    required this.jumlah,
    required this.totalHarga,
    required this.tanggal,
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'produk_id': produkId,
        'nama_produk': namaProduk,
        'harga_satuan': hargaSatuan,
        'jumlah': jumlah,
        'total_harga': totalHarga,
        'tanggal': tanggal.toIso8601String(),
      };

  factory Penjualan.fromMap(Map<String, Object?> m) => Penjualan(
        id: m['id'] as int?,
        produkId: m['produk_id'] as int?,
        namaProduk: m['nama_produk'] as String,
        hargaSatuan: m['harga_satuan'] as int,
        jumlah: m['jumlah'] as int,
        totalHarga: m['total_harga'] as int,
        tanggal: DateTime.parse(m['tanggal'] as String),
      );
}
