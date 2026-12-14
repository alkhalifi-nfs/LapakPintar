import 'package:material_ui/material_ui.dart';

import '../models/produk.dart';
import '../utils/format.dart';
import 'ikon_kategori.dart';
import 'label_stok.dart';

/// Kartu satu produk: nama, harga, stok + satuan, dan label status stok.
class KartuProduk extends StatelessWidget {
  const KartuProduk({super.key, required this.produk, this.onTap});
  final Produk produk;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            AvatarKategori(produk.kategori),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(produk.nama,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(formatRupiah(produk.harga),
                    style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                Text('Stok ${produk.stok} ${produk.satuan}', style: t.bodySmall),
              ]),
            ),
            LabelStok(produk.status),
          ]),
        ),
      ),
    );
  }
}
