import 'package:material_ui/material_ui.dart';

/// Ikon dan warna untuk setiap kategori produk.
IconData ikonKategori(String k) => switch (k) {
      'Makanan' => Icons.lunch_dining,
      'Minuman' => Icons.local_drink,
      'Sembako' => Icons.shopping_basket,
      'Kebutuhan Rumah' => Icons.cleaning_services,
      _ => Icons.widgets,
    };

Color warnaKategori(String k) => switch (k) {
      'Makanan' => const Color(0xFFE65100),
      'Minuman' => const Color(0xFF0277BD),
      'Sembako' => const Color(0xFF6D4C41),
      'Kebutuhan Rumah' => const Color(0xFF6A1B9A),
      _ => const Color(0xFF546E7A),
    };

class AvatarKategori extends StatelessWidget {
  const AvatarKategori(this.kategori, {super.key, this.ukuran = 44});
  final String kategori;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final w = warnaKategori(kategori);
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
          color: w.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(12)),
      child: Icon(ikonKategori(kategori), color: w, size: ukuran * 0.55),
    );
  }
}
