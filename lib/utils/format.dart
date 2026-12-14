import 'package:intl/intl.dart';

final NumberFormat _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

/// 15000 -> "Rp 15.000".
String formatRupiah(int nilai) => _rupiah.format(nilai);

/// "Senin, 14 Des 2026". Perlu `initializeDateFormatting('id_ID')` di main.
String formatTanggal(DateTime t) => DateFormat('EEEE, d MMM yyyy', 'id_ID').format(t);

/// "14 Des 2026".
String formatTanggalPendek(DateTime t) => DateFormat('d MMM yyyy', 'id_ID').format(t);

/// "14:30".
String formatJam(DateTime t) => DateFormat('HH:mm').format(t);

/// Nama hari singkat: "Sen".
String formatHariSingkat(DateTime t) => DateFormat('E', 'id_ID').format(t);

/// Batas atas angka yang diterima form.
const int kAngkaMaks = 2000000000;

/// Mengubah teks menjadi angka bulat >= 0. Null jika kosong, bukan angka,
/// atau lebih dari [kAngkaMaks].
int? parseAngka(String s) {
  final t = s.trim();
  if (t.isEmpty || !RegExp(r'^\d+$').hasMatch(t) || t.length > 10) return null;
  final v = int.parse(t);
  return v > kAngkaMaks ? null : v;
}

/// Batas atas sumbu Y grafik omzet; tidak pernah 0 agar grafik tetap tampil.
double chartMaxY(List<dynamic> data) {
  var maks = 0;
  for (final d in data) {
    if (d.omzet > maks) maks = d.omzet as int;
  }
  return maks == 0 ? 10000 : maks * 1.2;
}
