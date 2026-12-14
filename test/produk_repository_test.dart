import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_pintar/database/db_helper.dart';
import 'package:lapak_pintar/models/produk.dart';
import 'package:lapak_pintar/repositories/produk_repository.dart';

import 'test_db.dart';

Produk p(String nama, {String kategori = 'Makanan', int harga = 3500, int stok = 10, int min = 5}) =>
    Produk(nama: nama, kategori: kategori, satuan: 'pcs', harga: harga, stok: stok, stokMinimum: min);

void main() {
  late DbHelper db;
  late ProdukRepository repo;

  setUp(() {
    db = dbUji();
    repo = ProdukRepository(db);
  });
  tearDown(() => db.close());

  test('insert lalu getAll memuat produk', () async {
    final id = await repo.insert(p('Indomie Goreng'));
    final all = await repo.getAll();
    expect(all.single.id, id);
    expect((await repo.getById(id))!.nama, 'Indomie Goreng');
  });

  test('pencarian "indo" hanya mencocokkan nama (TC-08)', () async {
    await repo.insert(p('Indomie Goreng'));
    await repo.insert(p('Aqua 600ml', kategori: 'Minuman'));
    final r = await repo.getAll(query: 'indo');
    expect(r.map((e) => e.nama), ['Indomie Goreng']);
  });

  test('filter kategori digabung dengan pencarian', () async {
    await repo.insert(p('Teh Botol', kategori: 'Minuman'));
    await repo.insert(p('Teh Celup', kategori: 'Sembako'));
    final r = await repo.getAll(query: 'teh', kategori: 'Minuman');
    expect(r.map((e) => e.nama), ['Teh Botol']);
  });

  test('filter stok menipis (TC-09)', () async {
    await repo.insert(p('A', stok: 3));
    await repo.insert(p('B', stok: 5));
    await repo.insert(p('C', stok: 20));
    final r = await repo.getAll(hanyaMenipis: true);
    expect(r.map((e) => e.nama), ['A', 'B']);
  });

  test('search with quote and percent is safe', () async {
    await repo.insert(p("O'Neil Snack"));
    await repo.insert(p('Diskon 100%'));
    await repo.insert(p('Diskon 1000'));
    expect((await repo.getAll(query: "o'n")).map((e) => e.nama), ["O'Neil Snack"]);
    expect((await repo.getAll(query: '100%')).map((e) => e.nama), ['Diskon 100%']);
    expect(await repo.getAll(query: '_'), isEmpty);
  });

  test('tambah stok 10 pada stok 3 menjadi 13 (TC-06)', () async {
    final id = await repo.insert(p('Gula', stok: 3));
    await repo.tambahStok(id, 10);
    expect((await repo.getById(id))!.stok, 13);
    expect(() => repo.tambahStok(id, 0), throwsArgumentError);
  });

  test('update mengubah harga', () async {
    final id = await repo.insert(p('Kopi', harga: 2000));
    final lama = (await repo.getById(id))!;
    await repo.update(lama.copyWith(harga: 2500));
    expect((await repo.getById(id))!.harga, 2500);
  });

  test('delete menghapus produk dan melepas produk_id penjualan', () async {
    final id = await repo.insert(p('Roti'));
    final d = await db.database;
    await d.insert('penjualan', {
      'produk_id': id, 'nama_produk': 'Roti', 'harga_satuan': 3500,
      'jumlah': 1, 'total_harga': 3500, 'tanggal': DateTime.now().toIso8601String(),
    });
    expect(await repo.totalTerjual(id), 1);
    await repo.delete(id);
    expect(await repo.getById(id), isNull);
    final rows = await d.query('penjualan');
    expect(rows.single['produk_id'], isNull);
    expect(rows.single['nama_produk'], 'Roti');
  });
}
