import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/produk.dart';
import '../providers/produk_provider.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/segarkan.dart';
import '../widgets/ikon_kategori.dart';
import '../widgets/label_stok.dart';
import 'produk_form_page.dart';

/// FR-04 Detail produk dengan aksi Tambah Stok, Edit, dan Hapus.
class ProdukDetailPage extends StatelessWidget {
  const ProdukDetailPage({super.key, required this.produkId});
  final int produkId;

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProdukProvider>();
    final p = prov.semua.where((e) => e.id == produkId).firstOrNull;
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Produk tidak ditemukan')),
      );
    }
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                AvatarKategori(p.kategori, ukuran: 72),
                const SizedBox(height: 12),
                Text(p.nama,
                    textAlign: TextAlign.center,
                    style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(formatRupiah(p.harga),
                    style: t.titleLarge?.copyWith(color: kHijau, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                LabelStok(p.status),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(children: [
              _Baris(ikon: Icons.category_outlined, label: 'Kategori', nilai: p.kategori),
              _Baris(ikon: Icons.straighten, label: 'Satuan', nilai: p.satuan),
              _Baris(
                  ikon: Icons.inventory_2_outlined,
                  label: 'Stok saat ini',
                  nilai: '${p.stok} ${p.satuan}',
                  warna: LabelStok.warna(p.status)),
              _Baris(
                  ikon: Icons.warning_amber_rounded,
                  label: 'Batas minimum',
                  nilai: '${p.stokMinimum} ${p.satuan}'),
              FutureBuilder<int>(
                future: prov.totalTerjual(p.id!),
                builder: (_, s) => _Baris(
                    ikon: Icons.trending_up,
                    label: 'Total terjual',
                    nilai: s.hasData ? '${s.data} ${p.satuan}' : '…'),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => _tambahStok(context, p),
            icon: const Icon(Icons.add_box_outlined),
            label: const Text('Tambah Stok', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () async {
                  final ok = await Navigator.push<bool>(context,
                      MaterialPageRoute(builder: (_) => ProdukFormPage(produk: p)));
                  if (ok == true && context.mounted) {
                    await segarkanSemua(context);
                    if (context.mounted) tampilkanPesan(context, 'Produk berhasil diperbarui');
                  }
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: kMerah,
                    side: const BorderSide(color: kMerah)),
                onPressed: () => _hapus(context, p),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus'),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Future<void> _tambahStok(BuildContext context, Produk p) async {
    final jumlah = await showDialog<int>(
      context: context,
      builder: (_) => _DialogTambahStok(produk: p),
    );
    if (jumlah == null || !context.mounted) return;
    await context.read<ProdukProvider>().tambahStok(p.id!, jumlah);
    if (!context.mounted) return;
    await segarkanSemua(context);
    if (context.mounted) {
      tampilkanPesan(context, 'Stok ${p.nama} bertambah $jumlah ${p.satuan}');
    }
  }

  Future<void> _hapus(BuildContext context, Produk p) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.delete_outline, color: kMerah),
        title: const Text('Hapus produk?'),
        content: Text('"${p.nama}" akan dihapus. Riwayat penjualannya tetap tersimpan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kMerah),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true || !context.mounted) return;
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await context.read<ProdukProvider>().hapus(p.id!);
    if (!context.mounted) return;
    await segarkanSemua(context);
    nav.pop();
    messenger.showSnackBar(SnackBar(
        content: Text('${p.nama} dihapus'), behavior: SnackBarBehavior.floating));
  }
}

class _DialogTambahStok extends StatefulWidget {
  const _DialogTambahStok({required this.produk});
  final Produk produk;

  @override
  State<_DialogTambahStok> createState() => _DialogTambahStokState();
}

class _DialogTambahStokState extends State<_DialogTambahStok> {
  final _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _ok() {
    final n = parseAngka(_c.text);
    if (n == null || n <= 0) {
      setState(() => _error = 'Jumlah harus lebih dari 0');
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.produk;
    return AlertDialog(
      title: const Text('Tambah Stok'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${p.nama} · stok sekarang ${p.stok} ${p.satuan}'),
        const SizedBox(height: 12),
        TextField(
          controller: _c,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
          decoration: InputDecoration(
              labelText: 'Jumlah barang datang', suffixText: p.satuan, errorText: _error),
          onSubmitted: (_) => _ok(),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: _ok, child: const Text('Tambah')),
      ],
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris({required this.ikon, required this.label, required this.nilai, this.warna});
  final IconData ikon;
  final String label;
  final String nilai;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(ikon),
      title: Text(label),
      trailing: Text(nilai,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: warna)),
    );
  }
}
