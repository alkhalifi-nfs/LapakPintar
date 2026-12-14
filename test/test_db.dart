import 'package:lapak_pintar/database/db_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// DbHelper dengan database in-memory baru untuk setiap tes.
DbHelper dbUji() {
  sqfliteFfiInit();
  return DbHelper(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
}
