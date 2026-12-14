import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_pintar/models/periode.dart';
import 'package:lapak_pintar/models/produk.dart';
import 'package:lapak_pintar/models/penjualan.dart';

Produk _p({int stok = 10, int min = 5}) => Produk(
    nama: 'Indomie Goreng', kategori: 'Makanan', satuan: 'bungkus',
    harga: 3500, stok: stok, stokMinimum: min);

void main() {
  test('status stok', () {
    expect(_p(stok: 0).status, StatusStok.habis);
    expect(_p(stok: 5, min: 5).status, StatusStok.menipis);
    expect(_p(stok: 6, min: 5).status, StatusStok.aman);
  });

  test('Produk round-trip map', () {
    final p = _p().copyWith(id: 3);
    final q = Produk.fromMap(p.toMap());
    expect(q.id, 3);
    expect(q.nama, p.nama);
    expect(q.stokMinimum, 5);
    expect(p.toMap()['stok_minimum'], 5);
  });

  test('Penjualan round-trip map', () {
    final t = DateTime(2026, 12, 8, 14, 30);
    final j = Penjualan(produkId: null, namaProduk: 'Teh', hargaSatuan: 4000,
        jumlah: 2, totalHarga: 8000, tanggal: t);
    final k = Penjualan.fromMap({...j.toMap(), 'id': 1});
    expect(k.tanggal, t);
    expect(k.produkId, isNull);
    expect(k.totalHarga, 8000);
  });

  test('Periode.mulai', () {
    final now = DateTime(2026, 12, 14, 10);
    expect(Periode.hariIni.mulai(now), DateTime(2026, 12, 14));
    expect(Periode.tujuhHari.mulai(now), DateTime(2026, 12, 8));
    expect(Periode.bulanIni.mulai(now), DateTime(2026, 12, 1));
    expect(Periode.semua.mulai(now), isNull);
  });
}
