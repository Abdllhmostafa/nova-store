import 'package:flutter/widgets.dart';

/// Corner radii.
///
/// Sharp by default: a fashion storefront reads cleaner at 4px than at the
/// Material 3 pill, and it keeps the product photo as the loudest element.
abstract final class AppRadius {
  static const double none = 0;
  static const double xs = 2;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double pill = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));

  /// Buttons, inputs, size chips.
  static const BorderRadius control = smAll;

  /// Product images and cards.
  static const BorderRadius card = mdAll;

  /// Top corners of a bottom sheet.
  static const BorderRadius sheetTop = BorderRadius.vertical(top: Radius.circular(xl));
}
