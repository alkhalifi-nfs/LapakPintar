import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_pintar/utils/format.dart';

void main() {
  test('formatRupiah memakai titik ribuan tanpa desimal', () {
    expect(formatRupiah(15000), 'Rp 15.000');
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(2750000), 'Rp 2.750.000');
  });

  test('parseAngka rejects non-digits and overflow', () {
    expect(parseAngka('abc'), isNull);
    expect(parseAngka('1.000'), isNull);
    expect(parseAngka(''), isNull);
    expect(parseAngka('99999999999999999999'), isNull);
    expect(parseAngka('3500'), 3500);
    expect(parseAngka(' 12 '), 12);
  });
}
