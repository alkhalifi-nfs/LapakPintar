import 'package:material_ui/material_ui.dart';

/// Kartu kecil berisi ikon, label, dan nilai ringkasan.
class KartuRingkasan extends StatelessWidget {
  const KartuRingkasan({
    super.key,
    required this.ikon,
    required this.label,
    required this.nilai,
    required this.warna,
  });
  final IconData ikon;
  final String label;
  final String nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(ikon, color: warna, size: 22),
          ),
          const SizedBox(height: 10),
          Text(nilai, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          Text(label, style: t.bodySmall),
        ]),
      ),
    );
  }
}

/// Judul bagian dengan aksi opsional di kanan.
class JudulBagian extends StatelessWidget {
  const JudulBagian(this.judul, {super.key, this.aksi});
  final String judul;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(children: [
        Expanded(
          child: Text(judul,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ),
        ?aksi,
      ]),
    );
  }
}

/// Tampilan kosong dengan ikon dan pesan.
class TampilanKosong extends StatelessWidget {
  const TampilanKosong({super.key, required this.ikon, required this.pesan});
  final IconData ikon;
  final String pesan;

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme.outline;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(ikon, size: 48, color: w),
        const SizedBox(height: 8),
        Text(pesan, textAlign: TextAlign.center, style: TextStyle(color: w)),
      ]),
    );
  }
}
