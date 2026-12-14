import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Membuka database `lapak_pintar.db` dan membuat tabel.
class DbHelper {
  DbHelper({DatabaseFactory? factory, String? path})
      : _factory = factory ?? databaseFactory,
        _jalur = path;

  static const String namaDb = 'lapak_pintar.db';

  final DatabaseFactory _factory;
  final String? _jalur;
  Database? _db;

  Future<Database> get database async => _db ??= await _buka();

  Future<Database> _buka() async {
    final path = _jalur ?? p.join(await _factory.getDatabasesPath(), namaDb);
    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(version: 1, onCreate: _buatTabel),
    );
  }

  static Future<void> _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE produk (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        satuan TEXT NOT NULL,
        harga INTEGER NOT NULL,
        stok INTEGER NOT NULL,
        stok_minimum INTEGER NOT NULL DEFAULT 5
      )''');
    await db.execute('''
      CREATE TABLE penjualan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        produk_id INTEGER,
        nama_produk TEXT NOT NULL,
        harga_satuan INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        total_harga INTEGER NOT NULL,
        tanggal TEXT NOT NULL
      )''');
    await db.execute('CREATE INDEX idx_penjualan_tanggal ON penjualan(tanggal)');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
