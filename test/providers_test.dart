import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_pintar/database/db_helper.dart';
import 'package:lapak_pintar/models/laporan.dart';
import 'package:lapak_pintar/models/produk.dart';
import 'package:lapak_pintar/providers/penjualan_provider.dart';
import 'package:lapak_pintar/providers/produk_provider.dart';
import 'package:lapak_pintar/repositories/penjualan_repository.dart';
import 'package:lapak_pintar/repositories/produk_repository.dart';
import 'package:lapak_pintar/utils/format.dart';

import 'test_db.dart';

void main() {
  late DbHelper db;
  late ProdukProvider produk;
  late PenjualanProvider jual;
  final dicatat = <Produk>[];

  setUp(() async {
    db = dbUji();
    dicatat.clear();
    produk = ProdukProvider(ProdukRepository(db));
    jual = PenjualanProvider(PenjualanRepository(db), ProdukRepository(db),
        onStokMenipis: (p) async => dicatat.add(p));
    await produk.tambah(const Produk(nama: 'Indomie Goreng', kategori: 'Makanan',
        satuan: 'bungkus', harga: 3500, stok: 7, stokMinimum: 5));
    await produk.tambah(const Produk(nama: 'Aqua', kategori: 'Minuman',
        satuan: 'botol', harga: 4000, stok: 2, stokMinimum: 5));
  });
  tearDown(() => db.close());

  test('setQuery dan toggleMenipis memfilter daftar', () async {
    expect(produk.produk.length, 2);
    await produk.setQuery('indo');
    expect(produk.produk.map((e) => e.nama), ['Indomie Goreng']);
    await produk.setQuery('');
    await produk.toggleMenipis();
    expect(produk.produk.map((e) => e.nama), ['Aqua']);
    expect(produk.jumlahProduk, 2);
    expect(produk.menipis.map((e) => e.nama), ['Aqua']);
  });

  test('catat memperbarui omzet hari ini dan memicu notifikasi menipis', () async {
    final id = produk.semua.firstWhere((e) => e.nama == 'Indomie Goreng').id!;
    await jual.catat(id, 1);
    expect(jual.hariIni.omzet, 3500);
    expect(dicatat, isEmpty);
    await jual.catat(id, 1);
    expect(jual.hariIni.omzet, 7000);
    expect(dicatat.single.stok, 5);
    expect(jual.terbaru.length, 2);
  });

  test('chartMaxY tidak pernah 0', () {
    expect(chartMaxY([OmzetHarian(DateTime(2026), 0)]), 10000);
    expect(chartMaxY([OmzetHarian(DateTime(2026), 50000)]), 80000);
    expect(chartMaxY([OmzetHarian(DateTime(2026), 265000)]), 400000);
  });
}
