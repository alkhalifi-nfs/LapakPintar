import 'package:flutter/foundation.dart';

import '../models/laporan.dart';
import '../models/penjualan.dart';
import '../models/periode.dart';
import '../models/produk.dart';
import '../repositories/penjualan_repository.dart';
import '../repositories/produk_repository.dart';

/// State penjualan: riwayat, ringkasan dashboard, dan laporan.
class PenjualanProvider extends ChangeNotifier {
  PenjualanProvider(this._repo, this._produkRepo, {this.onStokMenipis});

  final PenjualanRepository _repo;
  final ProdukRepository _produkRepo;

  /// Dipanggil setelah penjualan membuat stok produk menipis/habis.
  final Future<void> Function(Produk p)? onStokMenipis;

  Periode _periodeRiwayat = Periode.hariIni;
  Periode _periodeLaporan = Periode.hariIni;
  List<Penjualan> _riwayat = [];
  List<Penjualan> _terbaru = [];
  RingkasanLaporan _hariIni = const RingkasanLaporan();
  RingkasanLaporan _laporan = const RingkasanLaporan();
  List<ProdukTerlaris> _terlaris = [];
  List<OmzetHarian> _omzet7Hari = [];

  Periode get periodeRiwayat => _periodeRiwayat;
  Periode get periodeLaporan => _periodeLaporan;
  List<Penjualan> get riwayat => _riwayat;
  List<Penjualan> get terbaru => _terbaru;
  RingkasanLaporan get hariIni => _hariIni;
  RingkasanLaporan get laporan => _laporan;
  List<ProdukTerlaris> get terlaris => _terlaris;
  List<OmzetHarian> get omzet7Hari => _omzet7Hari;

  Future<void> load() async {
    final now = DateTime.now();
    _riwayat = await _repo.getByPeriode(_periodeRiwayat, now: now);
    _terbaru = await _repo.terbaru();
    _hariIni = await _repo.ringkasan(Periode.hariIni, now: now);
    _laporan = await _repo.ringkasan(_periodeLaporan, now: now);
    _terlaris = await _repo.terlaris(_periodeLaporan, now: now);
    _omzet7Hari = await _repo.omzet7Hari(now: now);
    notifyListeners();
  }

  Future<void> setPeriodeRiwayat(Periode p) async {
    _periodeRiwayat = p;
    await load();
  }

  Future<void> setPeriodeLaporan(Periode p) async {
    _periodeLaporan = p;
    await load();
  }

  /// Mencatat penjualan. Melempar [StokTidakCukupException] jika stok kurang.
  Future<Penjualan> catat(int produkId, int jumlah) async {
    final s = await _repo.catat(produkId: produkId, jumlah: jumlah);
    final p = await _produkRepo.getById(produkId);
    if (p != null && p.status != StatusStok.aman) {
      try {
        await onStokMenipis?.call(p);
      } catch (_) {
        // Notifikasi gagal tidak boleh membatalkan penjualan yang sudah tersimpan.
      }
    }
    await load();
    return s;
  }

  Future<void> batalkan(int id) async {
    await _repo.batalkan(id);
    await load();
  }
}
