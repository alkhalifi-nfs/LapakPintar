import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/penjualan_provider.dart';
import '../providers/produk_provider.dart';

/// Memuat ulang data produk dan penjualan agar semua halaman ikut berubah.
Future<void> segarkanSemua(BuildContext context) async {
  final produk = context.read<ProdukProvider>();
  final jual = context.read<PenjualanProvider>();
  await Future.wait([produk.load(), jual.load()]);
}

void tampilkanPesan(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating));
}
