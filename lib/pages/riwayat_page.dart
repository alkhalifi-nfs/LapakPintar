import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/penjualan.dart';
import '../models/periode.dart';
import '../providers/penjualan_provider.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/segarkan.dart';
import '../widgets/kartu_ringkasan.dart';

/// FR-08 Riwayat penjualan per tanggal, dengan pembatalan.
class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PenjualanProvider>();
    final data = prov.riwayat;
    final total = data.fold<int>(0, (a, s) => a + s.totalHarga);

    // Kelompokkan per tanggal (data sudah urut terbaru di atas).
    final grup = <DateTime, List<Penjualan>>{};
    for (final s in data) {
      final h = DateTime(s.tanggal.year, s.tanggal.month, s.tanggal.day);
      grup.putIfAbsent(h, () => []).add(s);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Penjualan')),
      body: Column(children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final p in Periode.values) ...[
                ChoiceChip(
                  label: Text(p.label),
                  selected: prov.periodeRiwayat == p,
                  onSelected: (_) => prov.setPeriodeRiwayat(p),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Row(children: [
            Text('${data.length} transaksi'),
            const Spacer(),
            Text(formatRupiah(total),
                style: const TextStyle(fontWeight: FontWeight.w700, color: kHijau)),
          ]),
        ),
        Expanded(
          child: data.isEmpty
              ? const Center(
                  child: TampilanKosong(
                      ikon: Icons.receipt_long, pesan: 'Belum ada penjualan pada periode ini'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    for (final e in grup.entries) ...[
                      JudulBagian(formatTanggal(e.key),
                          aksi: Text(formatRupiah(
                              e.value.fold<int>(0, (a, s) => a + s.totalHarga)))),
                      Card(
                        child: Column(children: [
                          for (final s in e.value) _ItemRiwayat(s),
                        ]),
                      ),
                    ],
                  ],
                ),
        ),
      ]),
    );
  }
}

class _ItemRiwayat extends StatelessWidget {
  const _ItemRiwayat(this.s);
  final Penjualan s;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: kHijau.withValues(alpha: 0.12),
        child: Text(formatJam(s.tanggal),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kHijau)),
      ),
      title: Text(s.namaProduk, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${s.jumlah} × ${formatRupiah(s.hargaSatuan)}'),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(formatRupiah(s.totalHarga), style: const TextStyle(fontWeight: FontWeight.w700)),
        IconButton(
          tooltip: 'Batalkan penjualan',
          icon: const Icon(Icons.undo, color: kMerah),
          onPressed: () => _batalkan(context),
        ),
      ]),
    );
  }

  Future<void> _batalkan(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.undo, color: kMerah),
        title: const Text('Batalkan penjualan?'),
        content: Text('Penjualan ${s.namaProduk} × ${s.jumlah} '
            '(${formatRupiah(s.totalHarga)}) akan dihapus dan stoknya dikembalikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Tidak')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kMerah),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Ya, batalkan'),
          ),
        ],
      ),
    );
    if (ya != true || !context.mounted) return;
    await context.read<PenjualanProvider>().batalkan(s.id!);
    if (!context.mounted) return;
    await segarkanSemua(context);
    if (context.mounted) tampilkanPesan(context, 'Penjualan dibatalkan, stok dikembalikan');
  }
}
