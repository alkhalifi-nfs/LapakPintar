import '../database/db_helper.dart';
import '../models/produk.dart';

/// Semua query SQL untuk tabel `produk`.
class ProdukRepository {
  ProdukRepository(this._db);
  final DbHelper _db;

  static String _escapeLike(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  /// Daftar produk dengan pencarian nama (LIKE), filter kategori, dan
  /// filter stok menipis (stok <= stok_minimum). Semua filter bisa digabung.
  Future<List<Produk>> getAll({
    String query = '',
    String? kategori,
    bool hanyaMenipis = false,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    final q = query.trim();
    if (q.isNotEmpty) {
      where.add(r"nama LIKE ? ESCAPE '\'");
      args.add('%${_escapeLike(q)}%');
    }
    if (kategori != null) {
      where.add('kategori = ?');
      args.add(kategori);
    }
    if (hanyaMenipis) where.add('stok <= stok_minimum');
    final rows = await (await _db.database).query(
      'produk',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'nama COLLATE NOCASE',
    );
    return rows.map(Produk.fromMap).toList();
  }

  Future<Produk?> getById(int id) async {
    final rows = await (await _db.database)
        .query('produk', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Produk.fromMap(rows.first);
  }

  Future<int> insert(Produk p) async =>
      (await _db.database).insert('produk', p.toMap()..remove('id'));

  Future<void> update(Produk p) async {
    await (await _db.database)
        .update('produk', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  /// Menghapus produk. Riwayat penjualannya tetap ada (produk_id menjadi NULL).
  Future<void> delete(int id) async {
    await (await _db.database).transaction((txn) async {
      await txn.update('penjualan', {'produk_id': null},
          where: 'produk_id = ?', whereArgs: [id]);
      await txn.delete('produk', where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Stok baru = stok lama + jumlah. Jumlah harus > 0.
  Future<void> tambahStok(int id, int jumlah) async {
    if (jumlah <= 0) throw ArgumentError.value(jumlah, 'jumlah', 'harus > 0');
    await (await _db.database).rawUpdate(
        'UPDATE produk SET stok = stok + ? WHERE id = ?', [jumlah, id]);
  }

  /// Total unit produk ini yang sudah terjual.
  Future<int> totalTerjual(int id) async {
    final r = await (await _db.database).rawQuery(
        'SELECT COALESCE(SUM(jumlah), 0) AS t FROM penjualan WHERE produk_id = ?',
        [id]);
    return r.first['t'] as int;
  }
}
