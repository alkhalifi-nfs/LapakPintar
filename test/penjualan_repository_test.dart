import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_pintar/database/db_helper.dart';
import 'package:lapak_pintar/models/periode.dart';
import 'package:lapak_pintar/models/produk.dart';
import 'package:lapak_pintar/repositories/penjualan_repository.dart';
import 'package:lapak_pintar/repositories/produk_repository.dart';

import 'test_db.dart';

void main() {
  late DbHelper db;
  late ProdukRepository produk;
  late PenjualanRepository jual;
  final now = DateTime(2026, 12, 14, 10);

  Future<int> buat(String nama, {int harga = 3500, int stok = 10}) => produk.insert(Produk(
      nama: nama, kategori: 'Makanan', satuan: 'pcs', harga: harga, stok: stok, stokMinimum: 5));

  setUp(() {
    db = dbUji();
    produk = ProdukRepository(db);
    jual = PenjualanRepository(db);
  });
  tearDown(() => db.close());

  test('catat 2 pcs Rp 3.500 -> total 7000, stok -2, omzet +7000 (TC-10)', () async {
    final id = await buat('Indomie', stok: 10);
    final s = await jual.catat(produkId: id, jumlah: 2, waktu: now);
    expect(s.totalHarga, 7000);
    expect(s.hargaSatuan, 3500);
    expect((await produk.getById(id))!.stok, 8);
    final r = await jual.ringkasan(Periode.hariIni, now: now);
    expect(r.omzet, 7000);
    expect(r.jumlahTransaksi, 1);
    expect(r.barangTerjual, 2);
  });

  test('jumlah melebihi stok ditolak, stok tidak berubah (TC-11)', () async {
    final id = await buat('Aqua', stok: 3);
    expect(() => jual.catat(produkId: id, jumlah: 4, waktu: now),
        throwsA(isA<StokTidakCukupException>()));
    expect(() => jual.catat(produkId: id, jumlah: 0, waktu: now), throwsArgumentError);
    expect((await produk.getById(id))!.stok, 3);
    expect(await jual.terbaru(), isEmpty);
  });

  test('batalkan mengembalikan stok (TC-13)', () async {
    final id = await buat('Kopi', stok: 10);
    final s = await jual.catat(produkId: id, jumlah: 3, waktu: now);
    await jual.batalkan(s.id!);
    expect((await produk.getById(id))!.stok, 10);
    expect(await jual.terbaru(), isEmpty);
  });

  test('batalkan after produk deleted', () async {
    final id = await buat('Roti');
    final s = await jual.catat(produkId: id, jumlah: 1, waktu: now);
    await produk.delete(id);
    await jual.batalkan(s.id!);
    expect(await jual.terbaru(), isEmpty);
  });

  test('edit harga tidak mengubah riwayat lama (TC-05)', () async {
    final id = await buat('Teh', harga: 4000);
    await jual.catat(produkId: id, jumlah: 1, waktu: now);
    final p = (await produk.getById(id))!;
    await produk.update(p.copyWith(harga: 5000));
    final r = await jual.terbaru();
    expect(r.single.hargaSatuan, 4000);
    expect(r.single.totalHarga, 4000);
  });

  test('hari ini excludes yesterday 23:59', () async {
    final id = await buat('Gula', harga: 1000, stok: 50);
    await jual.catat(produkId: id, jumlah: 1, waktu: DateTime(2026, 12, 13, 23, 59));
    await jual.catat(produkId: id, jumlah: 2, waktu: DateTime(2026, 12, 14, 0, 0));
    expect((await jual.ringkasan(Periode.hariIni, now: now)).omzet, 2000);
    expect((await jual.getByPeriode(Periode.hariIni, now: now)).length, 1);
  });

  test('empty db reports zeros', () async {
    final r = await jual.ringkasan(Periode.tujuhHari, now: now);
    expect([r.omzet, r.jumlahTransaksi, r.barangTerjual], [0, 0, 0]);
    expect(await jual.terlaris(Periode.semua, now: now), isEmpty);
    final g = await jual.omzet7Hari(now: now);
    expect(g.length, 7);
    expect(g.every((e) => e.omzet == 0), isTrue);
    expect(g.first.hari, DateTime(2026, 12, 8));
    expect(g.last.hari, DateTime(2026, 12, 14));
  });

  test('terlaris urut dari jumlah terbanyak', () async {
    final a = await buat('A', stok: 50);
    final b = await buat('B', stok: 50);
    await jual.catat(produkId: a, jumlah: 2, waktu: now);
    await jual.catat(produkId: b, jumlah: 5, waktu: now);
    await jual.catat(produkId: a, jumlah: 1, waktu: now);
    final t = await jual.terlaris(Periode.hariIni, now: now);
    expect(t.map((e) => e.namaProduk), ['B', 'A']);
    expect(t.map((e) => e.jumlah), [5, 3]);
  });

  test('laporan 7 hari = jumlah penjualan 7 hari terakhir (TC-14)', () async {
    final id = await buat('X', harga: 1000, stok: 100);
    await jual.catat(produkId: id, jumlah: 1, waktu: DateTime(2026, 12, 7, 12)); // di luar
    await jual.catat(produkId: id, jumlah: 2, waktu: DateTime(2026, 12, 8, 8));
    await jual.catat(produkId: id, jumlah: 3, waktu: DateTime(2026, 12, 14, 9));
    expect((await jual.ringkasan(Periode.tujuhHari, now: now)).omzet, 5000);
    final g = await jual.omzet7Hari(now: now);
    expect(g.first.omzet, 2000);
    expect(g.last.omzet, 3000);
    expect(g.fold<int>(0, (a, e) => a + e.omzet), 5000);
  });
}
