/// Periode filter riwayat dan laporan.
enum Periode {
  hariIni('Hari ini'),
  tujuhHari('7 Hari'),
  bulanIni('Bulan ini'),
  semua('Semua');

  const Periode(this.label);
  final String label;

  /// Awal periode (jam 00:00), atau null untuk "Semua".
  DateTime? mulai(DateTime now) {
    final hariIni = DateTime(now.year, now.month, now.day);
    switch (this) {
      case Periode.hariIni:
        return hariIni;
      case Periode.tujuhHari:
        return DateTime(now.year, now.month, now.day - 6);
      case Periode.bulanIni:
        return DateTime(now.year, now.month, 1);
      case Periode.semua:
        return null;
    }
  }
}
