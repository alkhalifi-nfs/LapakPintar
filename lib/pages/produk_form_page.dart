import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/produk.dart';
import '../providers/produk_provider.dart';
import '../utils/format.dart';
import '../utils/konstanta.dart';

/// FR-02 / FR-05 Form tambah dan edit produk (satu halaman yang sama).
class ProdukFormPage extends StatefulWidget {
  const ProdukFormPage({super.key, this.produk, this.onSimpan});

  /// Diisi saat mode edit.
  final Produk? produk;

  /// Pengganti aksi simpan (untuk pengujian). Default: ProdukProvider.
  final Future<void> Function(Produk p)? onSimpan;

  @override
  State<ProdukFormPage> createState() => _ProdukFormPageState();
}

class _ProdukFormPageState extends State<ProdukFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama, _harga, _stok, _minimum;
  late String _kategori, _satuan;
  bool _menyimpan = false;

  bool get _edit => widget.produk != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    _nama = TextEditingController(text: p?.nama ?? '');
    _harga = TextEditingController(text: p == null ? '' : '${p.harga}');
    _stok = TextEditingController(text: p == null ? '' : '${p.stok}');
    _minimum = TextEditingController(text: '${p?.stokMinimum ?? 5}');
    _kategori = p?.kategori ?? kKategori.first;
    _satuan = p?.satuan ?? kSatuan.first;
  }

  @override
  void dispose() {
    for (final c in [_nama, _harga, _stok, _minimum]) {
      c.dispose();
    }
    super.dispose();
  }

  static String? validasiNama(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Nama produk wajib diisi' : null;

  static String? validasiHarga(String? v) {
    if (v == null || v.trim().isEmpty) return 'Harga wajib diisi';
    final n = parseAngka(v);
    if (n == null) return 'Harga harus berupa angka';
    if (n <= 0) return 'Harga harus lebih dari 0';
    return null;
  }

  static String? Function(String?) validasiNonNegatif(String label) => (v) {
        if (v == null || v.trim().isEmpty) return '$label wajib diisi';
        if (parseAngka(v) == null) return 'Harus angka ≥ 0';
        return null;
      };

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    final p = Produk(
      id: widget.produk?.id,
      nama: _nama.text.trim(),
      kategori: _kategori,
      satuan: _satuan,
      harga: parseAngka(_harga.text)!,
      stok: parseAngka(_stok.text)!,
      stokMinimum: parseAngka(_minimum.text)!,
    );
    try {
      if (widget.onSimpan != null) {
        await widget.onSimpan!(p);
      } else {
        final prov = context.read<ProdukProvider>();
        _edit ? await prov.ubah(p) : await prov.tambah(p);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final angka = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)];
    const jarak = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: Text(_edit ? 'Edit Produk' : 'Tambah Produk')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('field-nama'),
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Nama produk', prefixIcon: Icon(Icons.label_outline)),
              validator: validasiNama,
            ),
            jarak,
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: const InputDecoration(
                  labelText: 'Kategori', prefixIcon: Icon(Icons.category_outlined)),
              items: [for (final k in kKategori) DropdownMenuItem(value: k, child: Text(k))],
              onChanged: (v) => setState(() => _kategori = v!),
            ),
            jarak,
            DropdownButtonFormField<String>(
              initialValue: _satuan,
              decoration: const InputDecoration(
                  labelText: 'Satuan', prefixIcon: Icon(Icons.straighten)),
              items: [for (final s in kSatuan) DropdownMenuItem(value: s, child: Text(s))],
              onChanged: (v) => setState(() => _satuan = v!),
            ),
            jarak,
            TextFormField(
              key: const Key('field-harga'),
              controller: _harga,
              keyboardType: TextInputType.number,
              inputFormatters: angka,
              decoration: const InputDecoration(
                  labelText: 'Harga jual', prefixText: 'Rp ', prefixIcon: Icon(Icons.sell_outlined)),
              validator: validasiHarga,
            ),
            jarak,
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextFormField(
                  key: const Key('field-stok'),
                  controller: _stok,
                  keyboardType: TextInputType.number,
                  inputFormatters: angka,
                  decoration: InputDecoration(labelText: _edit ? 'Stok' : 'Stok awal'),
                  validator: validasiNonNegatif('Stok'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: const Key('field-minimum'),
                  controller: _minimum,
                  keyboardType: TextInputType.number,
                  inputFormatters: angka,
                  decoration: const InputDecoration(labelText: 'Batas minimum'),
                  validator: validasiNonNegatif('Batas minimum'),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Text('Produk ditandai "Menipis" jika stok ≤ batas minimum.',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('tombol-simpan'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
