/// Ringkasan penjualan satu periode (FR-10).
class RingkasanLaporan {
  final int omzet;
  final int jumlahTransaksi;
  final int barangTerjual;
  const RingkasanLaporan({this.omzet = 0, this.jumlahTransaksi = 0, this.barangTerjual = 0});
}

/// Satu baris produk terlaris.
class ProdukTerlaris {
  final String namaProduk;
  final int jumlah;
  final int omzet;
  const ProdukTerlaris({required this.namaProduk, required this.jumlah, required this.omzet});
}

/// Omzet satu hari untuk grafik 7 hari terakhir.
class OmzetHarian {
  final DateTime hari;
  final int omzet;
  const OmzetHarian(this.hari, this.omzet);
}
