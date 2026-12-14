import 'package:material_ui/material_ui.dart';

import '../models/produk.dart';
import '../theme.dart';

/// Label status stok: Aman (hijau), Menipis (oranye), Habis (merah).
class LabelStok extends StatelessWidget {
  const LabelStok(this.status, {super.key});
  final StatusStok status;

  static Color warna(StatusStok s) => switch (s) {
        StatusStok.aman => kHijau,
        StatusStok.menipis => kOranye,
        StatusStok.habis => kMerah,
      };

  static String teks(StatusStok s) => switch (s) {
        StatusStok.aman => 'Aman',
        StatusStok.menipis => 'Menipis',
        StatusStok.habis => 'Habis',
      };

  @override
  Widget build(BuildContext context) {
    final w = warna(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: w.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(teks(status),
          style: TextStyle(color: w, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
