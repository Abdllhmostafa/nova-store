import 'package:flutter/material.dart';

/// Nova Store palette.
///
/// The direction is the adidas storefront look: black and white as the base,
/// a neutral grey ramp for structure, one blue accent used sparingly, and red
/// only on sale prices. No gradients, no shadows, no third colour.
abstract final class AppColors {
  // Neutrals
  static const Color black = Color(0xFF000000);
  static const Color ink = Color(0xFF111111);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey50 = Color(0xFFF6F6F6);
  static const Color grey100 = Color(0xFFEFEFEF);
  static const Color grey200 = Color(0xFFE2E2E2);
  static const Color grey300 = Color(0xFFCFCFCF);
  static const Color grey400 = Color(0xFFA8A8A8);
  static const Color grey500 = Color(0xFF767677);
  static const Color grey600 = Color(0xFF565656);
  static const Color grey700 = Color(0xFF3A3A3A);
  static const Color grey800 = Color(0xFF1F1F1F);
  static const Color grey900 = Color(0xFF0B0B0B);

  // Accent: the adidas Originals blue, #0066B2.
  static const Color accent = Color(0xFF0066B2);
  static const Color accentPressed = Color(0xFF004E88);
  static const Color accentContainer = Color(0xFFE6F1F9);
  static const Color accentOnDark = Color(0xFF57A9E2);

  // Sale and stock states.
  static const Color sale = Color(0xFFEF3340);
  static const Color saleOnDark = Color(0xFFFF6B74);
  static const Color saleContainer = Color(0xFFFDECEE);
  static const Color success = Color(0xFF00A651);
  static const Color successOnDark = Color(0xFF3DD68C);
  static const Color warning = Color(0xFFB26A00);
  static const Color warningOnDark = Color(0xFFFFB74D);
}
