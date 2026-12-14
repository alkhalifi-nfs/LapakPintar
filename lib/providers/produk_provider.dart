import 'package:flutter/foundation.dart';

import '../models/produk.dart';
import '../repositories/produk_repository.dart';

/// State daftar produk beserta pencarian dan filter.
class ProdukProvider extends ChangeNotifier {
  ProdukProvider(this._repo);
  final ProdukRepository _repo;

  List<Produk> _produk = [];
  List<Produk> _semua = [];
  String _query = '';
  String? _kategori;
  bool _filterMenipis = false;
  bool _memuat = true;

  List<Produk> get produk => _produk;
  List<Produk> get semua => _semua;
  String get query => _query;
  String? get kategori => _kategori;
  bool get filterMenipis => _filterMenipis;
  bool get memuat => _memuat;
  int get jumlahProduk => _semua.length;

  /// Produk berstatus Menipis/Habis, stok paling sedikit di atas.
  List<Produk> get menipis =>
      _semua.where((p) => p.status != StatusStok.aman).toList()
        ..sort((a, b) => a.stok.compareTo(b.stok));

  int _generasi = 0;

  /// Memuat ulang data. Jika ada pemuatan yang lebih baru (mis. pengguna
  /// mengetik cepat), hasil pemuatan lama dibuang agar tidak menimpa.
  Future<void> load() async {
    final gen = ++_generasi;
    final semua = await _repo.getAll();
    final produk = await _repo.getAll(
        query: _query, kategori: _kategori, hanyaMenipis: _filterMenipis);
    if (gen != _generasi) return;
    _semua = semua;
    _produk = produk;
    _memuat = false;
    notifyListeners();
  }

  Future<void> setQuery(String q) async {
    _query = q;
    await load();
  }

  Future<void> setKategori(String? k) async {
    _kategori = k;
    await load();
  }

  Future<void> toggleMenipis() async {
    _filterMenipis = !_filterMenipis;
    await load();
  }

  Future<Produk?> getById(int id) => _repo.getById(id);

  Future<void> tambah(Produk p) async {
    await _repo.insert(p);
    await load();
  }

  Future<void> ubah(Produk p) async {
    await _repo.update(p);
    await load();
  }

  Future<void> hapus(int id) async {
    await _repo.delete(id);
    await load();
  }

  Future<void> tambahStok(int id, int jumlah) async {
    await _repo.tambahStok(id, jumlah);
    await load();
  }

  Future<int> totalTerjual(int id) => _repo.totalTerjual(id);
}
