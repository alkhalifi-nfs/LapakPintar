import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_pintar/models/produk.dart';
import 'package:lapak_pintar/pages/produk_form_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<List<Produk>> buka(WidgetTester tester) async {
    final disimpan = <Produk>[];
    await tester.pumpWidget(MaterialApp(
      home: ProdukFormPage(onSimpan: (p) async => disimpan.add(p)),
    ));
    return disimpan;
  }

  testWidgets('nama kosong menampilkan pesan dan tidak menyimpan (TC-03)', (tester) async {
    final disimpan = await buka(tester);
    await tester.enterText(find.byKey(const Key('field-harga')), '3500');
    await tester.enterText(find.byKey(const Key('field-stok')), '10');
    await tester.tap(find.byKey(const Key('tombol-simpan')));
    await tester.pump();
    expect(find.text('Nama produk wajib diisi'), findsOneWidget);
    expect(disimpan, isEmpty);
  });

  testWidgets('harga 0 ditolak (TC-04)', (tester) async {
    final disimpan = await buka(tester);
    await tester.enterText(find.byKey(const Key('field-nama')), 'Indomie');
    await tester.enterText(find.byKey(const Key('field-harga')), '0');
    await tester.enterText(find.byKey(const Key('field-stok')), '10');
    await tester.tap(find.byKey(const Key('tombol-simpan')));
    await tester.pump();
    expect(find.text('Harga harus lebih dari 0'), findsOneWidget);
    expect(disimpan, isEmpty);
  });

  testWidgets('data valid tersimpan', (tester) async {
    final disimpan = await buka(tester);
    await tester.enterText(find.byKey(const Key('field-nama')), ' Indomie ');
    await tester.enterText(find.byKey(const Key('field-harga')), '3500');
    await tester.enterText(find.byKey(const Key('field-stok')), '10');
    await tester.tap(find.byKey(const Key('tombol-simpan')));
    await tester.pumpAndSettle();
    expect(disimpan.single.nama, 'Indomie');
    expect(disimpan.single.stokMinimum, 5);
  });
}
