/// Status stok sebuah produk (FR-09).
enum StatusStok { aman, menipis, habis }

/// Model tabel `produk`.
class Produk {
  final int? id;
  final String nama;
  final String kategori;
  final String satuan;
  final int harga;
  final int stok;
  final int stokMinimum;

  const Produk({
    this.id,
    required this.nama,
    required this.kategori,
    required this.satuan,
    required this.harga,
    required this.stok,
    this.stokMinimum = 5,
  });

  /// Habis jika stok 0, Menipis jika stok <= batas minimum, selain itu Aman.
  StatusStok get status {
    if (stok <= 0) return StatusStok.habis;
    if (stok <= stokMinimum) return StatusStok.menipis;
    return StatusStok.aman;
  }

  Produk copyWith({
    int? id,
    String? nama,
    String? kategori,
    String? satuan,
    int? harga,
    int? stok,
    int? stokMinimum,
  }) {
    return Produk(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      satuan: satuan ?? this.satuan,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      stokMinimum: stokMinimum ?? this.stokMinimum,
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nama': nama,
        'kategori': kategori,
        'satuan': satuan,
        'harga': harga,
        'stok': stok,
        'stok_minimum': stokMinimum,
      };

  factory Produk.fromMap(Map<String, Object?> m) => Produk(
        id: m['id'] as int?,
        nama: m['nama'] as String,
        kategori: m['kategori'] as String,
        satuan: m['satuan'] as String,
        harga: m['harga'] as int,
        stok: m['stok'] as int,
        stokMinimum: m['stok_minimum'] as int,
      );
}
