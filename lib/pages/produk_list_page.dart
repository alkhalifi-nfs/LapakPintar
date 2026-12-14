import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/produk_provider.dart';
import '../theme.dart';
import '../utils/konstanta.dart';
import '../utils/segarkan.dart';
import '../widgets/kartu_produk.dart';
import '../widgets/kartu_ringkasan.dart';
import 'produk_detail_page.dart';
import 'produk_form_page.dart';

/// FR-03 Daftar produk dengan pencarian real-time dan filter.
class ProdukListPage extends StatefulWidget {
  const ProdukListPage({super.key});

  @override
  State<ProdukListPage> createState() => _ProdukListPageState();
}

class _ProdukListPageState extends State<ProdukListPage> {
  final _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProdukProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Produk')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _cari,
            onChanged: prov.setQuery,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: InputDecoration(
              hintText: 'Cari nama produk...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _cari.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _cari.clear();
                        prov.setQuery('');
                      },
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              FilterChip(
                label: const Text('Stok Menipis'),
                avatar: const Icon(Icons.warning_amber_rounded, size: 18, color: kOranye),
                selected: prov.filterMenipis,
                showCheckmark: false,
                selectedColor: kOranye.withValues(alpha: 0.18),
                onSelected: (_) {
                  FocusScope.of(context).unfocus();
                  prov.toggleMenipis();
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Semua'),
                selected: prov.kategori == null,
                onSelected: (_) => prov.setKategori(null),
              ),
              for (final k in kKategori) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(k),
                  selected: prov.kategori == k,
                  onSelected: (_) => prov.setKategori(prov.kategori == k ? null : k),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(child: _daftar(context, prov)),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-produk',
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
        onPressed: () async {
          final ok = await Navigator.push<bool>(
              context, MaterialPageRoute(builder: (_) => const ProdukFormPage()));
          if (ok == true && context.mounted) {
            await segarkanSemua(context);
            if (context.mounted) tampilkanPesan(context, 'Produk berhasil ditambahkan');
          }
        },
      ),
    );
  }

  Widget _daftar(BuildContext context, ProdukProvider prov) {
    if (prov.memuat) return const Center(child: CircularProgressIndicator());
    if (prov.produk.isEmpty) {
      final kosongTotal = prov.jumlahProduk == 0;
      return Center(
        child: TampilanKosong(
          ikon: kosongTotal ? Icons.inventory_2_outlined : Icons.search_off,
          pesan: kosongTotal
              ? 'Belum ada produk.\nTekan Tambah Produk untuk mulai.'
              : 'Produk tidak ditemukan',
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: prov.produk.length,
      itemBuilder: (context, i) {
        final p = prov.produk[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: KartuProduk(
            produk: p,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ProdukDetailPage(produkId: p.id!))),
          ),
        );
      },
    );
  }
}
