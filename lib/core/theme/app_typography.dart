import 'package:flutter/material.dart';

/// Type for Nova Store.
///
/// Family: IBM Plex Sans Arabic (SIL OFL 1.1), one family for both scripts, so
/// an Arabic product name and an English one sit on the same baseline with the
/// same weight and the same metrics. The font files ship in assets/fonts/.
///
/// Two rules this file follows:
///  * letterSpacing stays 0 everywhere. Arabic is a connected script, and any
///    tracking Flutter adds after shaping opens gaps inside joined words. The
///    tight display feel comes from heavy weights and short line heights, not
///    from tracking.
///  * line heights are chosen for Arabic first, because it needs more vertical
///    room than Latin at the same optical size. Latin reads fine at these.
abstract final class AppTypography {
  static const String fontFamily = 'NovaSans';

  /// Used if the bundled family is not registered yet, so the app never falls
  /// back to a font with no Arabic coverage.
  static const List<String> fontFallback = <String>['IBMPlexSansArabic', 'Roboto'];

  static TextStyle _s({
    required double size,
    required FontWeight weight,
    required double height,
    required Color color,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: 0,
      color: color,
    );
  }

  /// [primary] is the main text colour, [secondary] the muted one.
  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
  }) {
    return TextTheme(
      displayLarge: _s(size: 40, weight: FontWeight.w700, height: 1.2, color: primary),
      displayMedium: _s(size: 32, weight: FontWeight.w700, height: 1.22, color: primary),
      displaySmall: _s(size: 28, weight: FontWeight.w700, height: 1.25, color: primary),
      headlineLarge: _s(size: 24, weight: FontWeight.w700, height: 1.28, color: primary),
      headlineMedium: _s(size: 20, weight: FontWeight.w700, height: 1.3, color: primary),
      headlineSmall: _s(size: 18, weight: FontWeight.w600, height: 1.35, color: primary),
      titleLarge: _s(size: 18, weight: FontWeight.w600, height: 1.4, color: primary),
      titleMedium: _s(size: 16, weight: FontWeight.w600, height: 1.4, color: primary),
      titleSmall: _s(size: 14, weight: FontWeight.w600, height: 1.4, color: primary),
      bodyLarge: _s(size: 16, weight: FontWeight.w400, height: 1.6, color: primary),
      bodyMedium: _s(size: 14, weight: FontWeight.w400, height: 1.6, color: primary),
      bodySmall: _s(size: 12, weight: FontWeight.w400, height: 1.55, color: secondary),
      labelLarge: _s(size: 14, weight: FontWeight.w600, height: 1.3, color: primary),
      labelMedium: _s(size: 12, weight: FontWeight.w600, height: 1.3, color: primary),
      labelSmall: _s(size: 11, weight: FontWeight.w600, height: 1.3, color: secondary),
    );
  }
}

/// Price and discount type. Kept out of the TextTheme because a price needs its
/// own colour and its own weight, and the shop shows three of them at once.
abstract final class AppPriceStyles {
  static TextStyle current(Color color, {bool large = false}) {
    return AppTypography._s(
      size: large ? 20 : 16,
      weight: FontWeight.w700,
      height: 1.25,
      color: color,
    );
  }

  static TextStyle original(Color color) {
    return AppTypography._s(size: 13, weight: FontWeight.w400, height: 1.25, color: color)
        .copyWith(decoration: TextDecoration.lineThrough, decorationColor: color);
  }

  static TextStyle discount(Color color) {
    return AppTypography._s(size: 11, weight: FontWeight.w700, height: 1.1, color: color);
  }

  static TextStyle badge(Color color) {
    return AppTypography._s(size: 10, weight: FontWeight.w700, height: 1.1, color: color);
  }
}
