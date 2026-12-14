import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/laporan.dart';
import '../models/periode.dart';
import '../providers/penjualan_provider.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/kartu_ringkasan.dart';

/// FR-10 Laporan penjualan per periode + grafik omzet 7 hari.
class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PenjualanProvider>();
    final r = prov.laporan;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Wrap(spacing: 8, children: [
            for (final p in [Periode.hariIni, Periode.tujuhHari, Periode.bulanIni])
              ChoiceChip(
                label: Text(p.label),
                selected: prov.periodeLaporan == p,
                onSelected: (_) => prov.setPeriodeLaporan(p),
              ),
          ]),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Total omzet · ${prov.periodeLaporan.label}', style: t.bodyMedium),
                const SizedBox(height: 4),
                Text(formatRupiah(r.omzet),
                    style: t.headlineMedium?.copyWith(color: kHijau, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: KartuRingkasan(
                  ikon: Icons.receipt_long,
                  label: 'Jumlah transaksi',
                  nilai: '${r.jumlahTransaksi}',
                  warna: const Color(0xFF1565C0)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KartuRingkasan(
                  ikon: Icons.shopping_basket_outlined,
                  label: 'Barang terjual',
                  nilai: '${r.barangTerjual}',
                  warna: const Color(0xFF6A1B9A)),
            ),
          ]),
          const JudulBagian('Omzet 7 Hari Terakhir'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
              child: SizedBox(height: 220, child: _GrafikOmzet(prov.omzet7Hari)),
            ),
          ),
          const JudulBagian('5 Produk Terlaris'),
          if (prov.terlaris.isEmpty)
            const Card(
                child: TampilanKosong(
                    ikon: Icons.bar_chart, pesan: 'Belum ada penjualan pada periode ini'))
          else
            Card(
              child: Column(children: [
                for (final (i, p) in prov.terlaris.indexed)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: i == 0 ? const Color(0xFFFFC107) : kHijau.withValues(alpha: 0.12),
                      child: Text('${i + 1}',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: i == 0 ? Colors.black87 : kHijau)),
                    ),
                    title: Text(p.namaProduk, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${p.jumlah} terjual'),
                    trailing: Text(formatRupiah(p.omzet),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
              ]),
            ),
        ],
      ),
    );
  }
}

class _GrafikOmzet extends StatelessWidget {
  const _GrafikOmzet(this.data);
  final List<OmzetHarian> data;

  static String _singkat(double v) {
    if (v >= 1000000) {
      final jt = v / 1000000;
      return '${jt == jt.roundToDouble() ? jt.toInt() : jt.toStringAsFixed(1)}jt';
    }
    if (v >= 1000) return '${(v / 1000).round()}rb';
    return v.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final teks = Theme.of(context).textTheme.bodySmall;
    final garis = Theme.of(context).colorScheme.outlineVariant;
    final maxY = chartMaxY(data);
    return BarChart(
      BarChartData(
        maxY: maxY,
        minY: 0,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (_) => FlLine(color: garis, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              interval: maxY / 4,
              getTitlesWidget: (v, meta) =>
                  SideTitleWidget(meta: meta, child: Text(_singkat(v), style: teks)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                if (i < 0 || i >= data.length) return const SizedBox.shrink();
                return SideTitleWidget(
                    meta: meta, child: Text(formatHariSingkat(data[i].hari), style: teks));
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
              formatRupiah(rod.toY.toInt()),
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        barGroups: [
          for (final (i, d) in data.indexed)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: d.omzet.toDouble(),
                width: 22,
                color: i == data.length - 1 ? kHijau : kHijau.withValues(alpha: 0.55),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ]),
        ],
      ),
    );
  }
}
