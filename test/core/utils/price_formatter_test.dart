import 'package:flutter_test/flutter_test.dart';
import 'package:nova_store/core/utils/price_formatter.dart';

void main() {
  group('PriceFormatter', () {
    test('formats whole EGP amounts without trailing decimals', () {
      expect(PriceFormatter.egp(89900), '899 EGP');
      expect(PriceFormatter.egpValue(120000), '1200');
    });

    test('formats fractional EGP amounts with two decimals', () {
      expect(PriceFormatter.egp(89950), '899.50 EGP');
      expect(PriceFormatter.egpValue(35925), '359.25');
    });

    test('formats zero correctly', () {
      expect(PriceFormatter.egp(0), '0 EGP');
    });
  });
}
