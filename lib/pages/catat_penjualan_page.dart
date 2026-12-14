import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/produk.dart';
import '../providers/penjualan_provider.dart';
import '../providers/produk_provider.dart';
import '../repositories/penjualan_repository.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/segarkan.dart';
import '../widgets/ikon_kategori.dart';

/// FR-07 Catat satu penjualan; stok berkurang otomatis.
class CatatPenjualanPage extends StatefulWidget {
  const CatatPenjualanPage({super.key});

  @override
  State<CatatPenjualanPage> createState() => _CatatPenjualanPageState();
}

class _CatatPenjualanPageState extends State<CatatPenjualanPage> {
  String _cari = '';
  Produk? _dipilih;
  int _jumlah = 1;
  bool _menyimpan = false;

  void _pilih(Produk p) => setState(() {
        _dipilih = p;
        _jumlah = 1;
      });

  Future<void> _simpan() async {
    final p = _dipilih!;
    setState(() => _menyimpan = true);
    try {
      final s = await context.read<PenjualanProvider>().catat(p.id!, _jumlah);
      if (!mounted) return;
      await segarkanSemua(context);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Penjualan tersimpan: ${s.namaProduk} × ${s.jumlah} = '
            '${formatRupiah(s.totalHarga)}'),
      ));
    } on StokTidakCukupException catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      tampilkanPesan(context, 'Stok tidak cukup. Sisa stok ${e.sisa} ${p.satuan}.');
      await segarkanSemua(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final semua = context.watch<ProdukProvider>().semua;
    final q = _cari.trim().toLowerCase();
    final daftar = q.isEmpty
        ? semua
        : semua.where((p) => p.nama.toLowerCase().contains(q)).toList();
    // Ambil data terbaru produk terpilih (stok bisa berubah).
    final dipilih = _dipilih == null
        ? null
        : semua.where((p) => p.id == _dipilih!.id).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Catat Penjualan')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _cari = v),
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: const InputDecoration(
                hintText: 'Cari produk yang dibeli...', prefixIcon: Icon(Icons.search)),
          ),
        ),
        Expanded(
          child: daftar.isEmpty
              ? Center(
                  child: Text(semua.isEmpty
                      ? 'Belum ada produk. Tambahkan produk dulu.'
                      : 'Produk tidak ditemukan'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  itemCount: daftar.length,
                  itemBuilder: (context, i) {
                    final p = daftar[i];
                    final habis = p.stok <= 0;
                    final aktif = dipilih?.id == p.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                              color: aktif ? kHijau : Colors.transparent, width: 2),
                        ),
                        child: ListTile(
                          enabled: !habis,
                          onTap: habis ? null : () => _pilih(p),
                          leading: AvatarKategori(p.kategori, ukuran: 40),
                          title: Text(p.nama, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(habis
                              ? 'Stok habis'
                              : '${formatRupiah(p.harga)} · stok ${p.stok} ${p.satuan}'),
                          trailing: aktif
                              ? const Icon(Icons.check_circle, color: kHijau)
                              : null,
                        ),
                      ),
                    );
                  },
                ),
        ),
        _PanelBawah(
          produk: dipilih,
          jumlah: _jumlah,
          menyimpan: _menyimpan,
          onKurang: () => setState(() => _jumlah--),
          onTambah: () => setState(() => _jumlah++),
          onSimpan: _simpan,
        ),
      ]),
    );
  }
}

class _PanelBawah extends StatelessWidget {
  const _PanelBawah({
    required this.produk,
    required this.jumlah,
    required this.menyimpan,
    required this.onKurang,
    required this.onTambah,
    required this.onSimpan,
  });
  final Produk? produk;
  final int jumlah;
  final bool menyimpan;
  final VoidCallback onKurang, onTambah, onSimpan;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final p = produk;
    final valid = p != null && jumlah >= 1 && jumlah <= p.stok;
    return Material(
      elevation: 8,
      color: skema.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: p == null
              ? const SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Pilih produk terlebih dahulu', textAlign: TextAlign.center),
                  ),
                )
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.nama,
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        Text('Sisa stok: ${p.stok} ${p.satuan}', style: t.bodySmall),
                      ]),
                    ),
                    IconButton.filledTonal(
                      key: const Key('tombol-kurang'),
                      onPressed: jumlah > 1 ? onKurang : null,
                      icon: const Icon(Icons.remove),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text('$jumlah',
                          key: const Key('teks-jumlah'),
                          textAlign: TextAlign.center,
                          style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    IconButton.filledTonal(
                      key: const Key('tombol-tambah'),
                      onPressed: jumlah < p.stok ? onTambah : null,
                      icon: const Icon(Icons.add),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Text('Total', style: t.titleMedium),
                    const Spacer(),
                    Text(formatRupiah(p.harga * jumlah),
                        style: t.headlineSmall?.copyWith(
                            color: kHijau, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const Key('tombol-simpan-penjualan'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    onPressed: valid && !menyimpan ? onSimpan : null,
                    icon: const Icon(Icons.check),
                    label: const Text('Simpan', style: TextStyle(fontSize: 16)),
                  ),
                ]),
        ),
      ),
    );
  }
}
