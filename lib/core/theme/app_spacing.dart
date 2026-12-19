import 'package:flutter/widgets.dart';

/// Spacing scale. 4pt base, doubling where it matters.
///
/// The whitespace is part of the look, so prefer these over magic numbers.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;
  static const double giant = 64;

  /// Horizontal page padding. One value for every screen.
  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: lg);

  /// Gap between grid tiles.
  static const double gridGap = md;

  /// Gap between page sections.
  static const double sectionGap = xxxl;

  /// Inner padding of a product card.
  static const EdgeInsets card = EdgeInsets.all(md);

  /// Inner padding of a bottom sheet.
  static const EdgeInsets sheet = EdgeInsets.fromLTRB(lg, sm, lg, xxl);
}
