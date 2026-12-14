import '../database/db_helper.dart';
import '../models/laporan.dart';
import '../models/penjualan.dart';
import '../models/periode.dart';

/// Dilempar saat jumlah penjualan melebihi stok.
class StokTidakCukupException implements Exception {
  StokTidakCukupException(this.sisa);
  final int sisa;
  @override
  String toString() => 'Stok tidak cukup (sisa $sisa)';
}

/// Semua query SQL untuk tabel `penjualan` dan laporannya.
class PenjualanRepository {
  PenjualanRepository(this._db);
  final DbHelper _db;

  /// Mencatat satu penjualan dan mengurangi stok dalam satu transaksi.
  Future<Penjualan> catat({required int produkId, required int jumlah, DateTime? waktu}) async {
    if (jumlah < 1) throw ArgumentError.value(jumlah, 'jumlah', 'minimal 1');
    final db = await _db.database;
    return db.transaction((txn) async {
      final rows = await txn.query('produk', where: 'id = ?', whereArgs: [produkId], limit: 1);
      if (rows.isEmpty) throw StateError('Produk tidak ditemukan');
      final p = rows.first;
      final stok = p['stok'] as int;
      if (jumlah > stok) throw StokTidakCukupException(stok);
      final harga = p['harga'] as int;
      final s = Penjualan(
        produkId: produkId,
        namaProduk: p['nama'] as String,
        hargaSatuan: harga,
        jumlah: jumlah,
        totalHarga: harga * jumlah,
        tanggal: waktu ?? DateTime.now(),
      );
      final id = await txn.insert('penjualan', s.toMap());
      await txn.rawUpdate('UPDATE produk SET stok = stok - ? WHERE id = ?', [jumlah, produkId]);
      return Penjualan.fromMap({...s.toMap(), 'id': id});
    });
  }

  /// Menghapus penjualan dan mengembalikan stok jika produknya masih ada.
  Future<void> batalkan(int id) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      final rows = await txn.query('penjualan', where: 'id = ?', whereArgs: [id], limit: 1);
      if (rows.isEmpty) return;
      final s = Penjualan.fromMap(rows.first);
      if (s.produkId != null) {
        await txn.rawUpdate(
            'UPDATE produk SET stok = stok + ? WHERE id = ?', [s.jumlah, s.produkId]);
      }
      await txn.delete('penjualan', where: 'id = ?', whereArgs: [id]);
    });
  }

  ({String? where, List<Object?>? args}) _filter(Periode p, DateTime now) {
    final m = p.mulai(now);
    if (m == null) return (where: null, args: null);
    return (where: 'tanggal >= ?', args: [m.toIso8601String()]);
  }

  /// Penjualan dalam periode, terbaru di atas.
  Future<List<Penjualan>> getByPeriode(Periode p, {DateTime? now}) async {
    final f = _filter(p, now ?? DateTime.now());
    final rows = await (await _db.database).query('penjualan',
        where: f.where, whereArgs: f.args, orderBy: 'tanggal DESC, id DESC');
    return rows.map(Penjualan.fromMap).toList();
  }

  Future<List<Penjualan>> terbaru({int limit = 5}) async {
    final rows = await (await _db.database)
        .query('penjualan', orderBy: 'tanggal DESC, id DESC', limit: limit);
    return rows.map(Penjualan.fromMap).toList();
  }

  Future<RingkasanLaporan> ringkasan(Periode p, {DateTime? now}) async {
    final f = _filter(p, now ?? DateTime.now());
    final r = await (await _db.database).rawQuery(
      'SELECT COALESCE(SUM(total_harga),0) AS omzet, COUNT(*) AS trx, '
      'COALESCE(SUM(jumlah),0) AS barang FROM penjualan'
      '${f.where == null ? '' : ' WHERE ${f.where}'}',
      f.args,
    );
    final m = r.first;
    return RingkasanLaporan(
      omzet: m['omzet'] as int,
      jumlahTransaksi: m['trx'] as int,
      barangTerjual: m['barang'] as int,
    );
  }

  Future<List<ProdukTerlaris>> terlaris(Periode p, {int limit = 5, DateTime? now}) async {
    final f = _filter(p, now ?? DateTime.now());
    final r = await (await _db.database).rawQuery(
      'SELECT nama_produk, SUM(jumlah) AS jml, SUM(total_harga) AS omzet FROM penjualan'
      '${f.where == null ? '' : ' WHERE ${f.where}'} '
      'GROUP BY nama_produk ORDER BY jml DESC, omzet DESC LIMIT ?',
      [...?f.args, limit],
    );
    return r
        .map((m) => ProdukTerlaris(
            namaProduk: m['nama_produk'] as String,
            jumlah: m['jml'] as int,
            omzet: m['omzet'] as int))
        .toList();
  }

  /// Omzet per hari untuk 7 hari terakhir (lama -> hari ini), hari kosong = 0.
  Future<List<OmzetHarian>> omzet7Hari({DateTime? now}) async {
    final n = now ?? DateTime.now();
    final mulai = DateTime(n.year, n.month, n.day - 6);
    final r = await (await _db.database).rawQuery(
      'SELECT substr(tanggal,1,10) AS hari, SUM(total_harga) AS omzet FROM penjualan '
      'WHERE tanggal >= ? GROUP BY hari',
      [mulai.toIso8601String()],
    );
    final peta = {for (final m in r) m['hari'] as String: m['omzet'] as int};
    return List.generate(7, (i) {
      final h = DateTime(mulai.year, mulai.month, mulai.day + i);
      return OmzetHarian(h, peta[h.toIso8601String().substring(0, 10)] ?? 0);
    });
  }
}
