class PriceFormatter {
  PriceFormatter._();

  /// Formats an integer price in piasters (e.g. `89900`) into an EGP string
  /// (e.g. `'899 EGP'` or `'899.50 EGP'`).
  static String egp(num piasters) => '${egpValue(piasters)} EGP';

  /// Formats an integer price in piasters without the currency suffix.
  static String egpValue(num piasters) {
    final value = piasters / 100;
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }
}
