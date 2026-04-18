import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/core/locale/turkish_locale.dart';

void main() {
  test('Turkish lower case conversions', () {
    expect(trLower('İSTANBUL'), 'istanbul');
    expect(trLower('IŞIK'), 'ışık');
  });

  test('Turkish upper case conversions', () {
    expect(trUpper('iyi'), 'İYİ');
    expect(trUpper('ışık'), 'IŞIK');
  });
}
