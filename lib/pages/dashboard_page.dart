import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/penjualan_provider.dart';
import '../providers/produk_provider.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/segarkan.dart';
import '../widgets/ikon_kategori.dart';
import '../widgets/kartu_ringkasan.dart';
import '../widgets/label_stok.dart';
import 'catat_penjualan_page.dart';
import 'produk_detail_page.dart';

/// FR-01 Dashboard: ringkasan kondisi toko hari ini.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.keTab});

  /// Pindah ke tab lain di HomeShell (1 = Produk, 2 = Riwayat).
  final ValueChanged<int>? keTab;

  @override
  Widget build(BuildContext context) {
    final produk = context.watch<ProdukProvider>();
    final jual = context.watch<PenjualanProvider>();
    final tema = context.watch<ThemeProvider>();
    final t = Theme.of(context).textTheme;
    final menipis = produk.menipis.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('LapakPintar'),
          Text(formatTanggal(DateTime.now()),
              style: t.bodySmall?.copyWith(fontWeight: FontWeight.w400)),
        ]),
        actions: [
          IconButton(
            tooltip: tema.gelap ? 'Tema terang' : 'Tema gelap',
            icon: Icon(tema.gelap ? Icons.light_mode : Icons.dark_mode),
            onPressed: tema.toggle,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => segarkanSemua(context),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            _KartuOmzet(omzet: jual.hariIni.omzet, transaksi: jual.hariIni.jumlahTransaksi),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: KartuRingkasan(
                  ikon: Icons.inventory_2,
                  label: 'Jumlah produk',
                  nilai: '${produk.jumlahProduk}',
                  warna: const Color(0xFF1565C0),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: KartuRingkasan(
                  ikon: Icons.warning_amber_rounded,
                  label: 'Stok menipis',
                  nilai: '${produk.menipis.length}',
                  warna: kOranye,
                ),
              ),
            ]),
            JudulBagian('Stok Menipis',
                aksi: TextButton(onPressed: () => keTab?.call(1), child: const Text('Lihat produk'))),
            if (menipis.isEmpty)
              const Card(
                child: TampilanKosong(
                    ikon: Icons.check_circle_outline, pesan: 'Semua stok masih aman'),
              )
            else
              Card(
                child: Column(children: [
                  for (final p in menipis)
                    ListTile(
                      leading: AvatarKategori(p.kategori, ukuran: 38),
                      title: Text(p.nama, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('Sisa ${p.stok} ${p.satuan} · minimum ${p.stokMinimum}'),
                      trailing: LabelStok(p.status),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ProdukDetailPage(produkId: p.id!))),
                    ),
                ]),
              ),
            JudulBagian('Penjualan Terakhir',
                aksi: TextButton(onPressed: () => keTab?.call(2), child: const Text('Lihat riwayat'))),
            if (jual.terbaru.isEmpty)
              const Card(
                child: TampilanKosong(
                    ikon: Icons.receipt_long, pesan: 'Belum ada penjualan.\nTekan Catat Penjualan untuk mulai.'),
              )
            else
              Card(
                child: Column(children: [
                  for (final s in jual.terbaru)
                    ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0x1F2E7D32),
                        child: Icon(Icons.shopping_bag_outlined, color: kHijau),
                      ),
                      title: Text(s.namaProduk, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${s.jumlah} × ${formatRupiah(s.hargaSatuan)} · '
                          '${formatTanggalPendek(s.tanggal)} ${formatJam(s.tanggal)}'),
                      trailing: Text(formatRupiah(s.totalHarga),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                ]),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-catat',
        icon: const Icon(Icons.point_of_sale),
        label: const Text('Catat Penjualan'),
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const CatatPenjualanPage())),
      ),
    );
  }
}

class _KartuOmzet extends StatelessWidget {
  const _KartuOmzet({required this.omzet, required this.transaksi});
  final int omzet;
  final int transaksi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.payments_outlined, color: Colors.white70, size: 20),
          SizedBox(width: 6),
          Text('Omzet hari ini', style: TextStyle(color: Colors.white70)),
        ]),
        const SizedBox(height: 6),
        Text(formatRupiah(omzet),
            style: const TextStyle(
                color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20)),
          child: Text('$transaksi transaksi hari ini',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}
