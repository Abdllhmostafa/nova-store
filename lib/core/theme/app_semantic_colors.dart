import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Colours that mean something, not just colours that look nice.
///
/// Reach them with `NovaColors.of(context)` so a widget follows light and dark
/// without checking brightness itself.
@immutable
class NovaColors extends ThemeExtension<NovaColors> {
  const NovaColors({
    required this.price,
    required this.priceOriginal,
    required this.discountBackground,
    required this.discountForeground,
    required this.imagePlaceholder,
    required this.chipBorder,
    required this.chipSelectedBackground,
    required this.chipSelectedForeground,
    required this.inStock,
    required this.lowStock,
    required this.outOfStock,
    required this.navUnselected,
  });

  final Color price;
  final Color priceOriginal;
  final Color discountBackground;
  final Color discountForeground;
  final Color imagePlaceholder;
  final Color chipBorder;
  final Color chipSelectedBackground;
  final Color chipSelectedForeground;
  final Color inStock;
  final Color lowStock;
  final Color outOfStock;
  final Color navUnselected;

  static const NovaColors light = NovaColors(
    price: AppColors.ink,
    priceOriginal: AppColors.grey500,
    discountBackground: AppColors.sale,
    discountForeground: AppColors.white,
    imagePlaceholder: AppColors.grey100,
    chipBorder: AppColors.grey300,
    chipSelectedBackground: AppColors.black,
    chipSelectedForeground: AppColors.white,
    inStock: AppColors.success,
    lowStock: AppColors.warning,
    outOfStock: AppColors.grey400,
    navUnselected: AppColors.grey500,
  );

  static const NovaColors dark = NovaColors(
    price: AppColors.white,
    priceOriginal: AppColors.grey400,
    discountBackground: AppColors.saleOnDark,
    discountForeground: AppColors.black,
    imagePlaceholder: Color(0xFF171717),
    chipBorder: AppColors.grey700,
    chipSelectedBackground: AppColors.white,
    chipSelectedForeground: AppColors.black,
    inStock: AppColors.successOnDark,
    lowStock: AppColors.warningOnDark,
    outOfStock: Color(0xFF6B6B6B),
    navUnselected: AppColors.grey400,
  );

  static NovaColors of(BuildContext context) {
    return Theme.of(context).extension<NovaColors>() ?? light;
  }

  @override
  NovaColors copyWith({
    Color? price,
    Color? priceOriginal,
    Color? discountBackground,
    Color? discountForeground,
    Color? imagePlaceholder,
    Color? chipBorder,
    Color? chipSelectedBackground,
    Color? chipSelectedForeground,
    Color? inStock,
    Color? lowStock,
    Color? outOfStock,
    Color? navUnselected,
  }) {
    return NovaColors(
      price: price ?? this.price,
      priceOriginal: priceOriginal ?? this.priceOriginal,
      discountBackground: discountBackground ?? this.discountBackground,
      discountForeground: discountForeground ?? this.discountForeground,
      imagePlaceholder: imagePlaceholder ?? this.imagePlaceholder,
      chipBorder: chipBorder ?? this.chipBorder,
      chipSelectedBackground: chipSelectedBackground ?? this.chipSelectedBackground,
      chipSelectedForeground: chipSelectedForeground ?? this.chipSelectedForeground,
      inStock: inStock ?? this.inStock,
      lowStock: lowStock ?? this.lowStock,
      outOfStock: outOfStock ?? this.outOfStock,
      navUnselected: navUnselected ?? this.navUnselected,
    );
  }

  @override
  NovaColors lerp(ThemeExtension<NovaColors>? other, double t) {
    if (other is! NovaColors) return this;
    return NovaColors(
      price: Color.lerp(price, other.price, t)!,
      priceOriginal: Color.lerp(priceOriginal, other.priceOriginal, t)!,
      discountBackground: Color.lerp(discountBackground, other.discountBackground, t)!,
      discountForeground: Color.lerp(discountForeground, other.discountForeground, t)!,
      imagePlaceholder: Color.lerp(imagePlaceholder, other.imagePlaceholder, t)!,
      chipBorder: Color.lerp(chipBorder, other.chipBorder, t)!,
      chipSelectedBackground: Color.lerp(chipSelectedBackground, other.chipSelectedBackground, t)!,
      chipSelectedForeground: Color.lerp(chipSelectedForeground, other.chipSelectedForeground, t)!,
      inStock: Color.lerp(inStock, other.inStock, t)!,
      lowStock: Color.lerp(lowStock, other.lowStock, t)!,
      outOfStock: Color.lerp(outOfStock, other.outOfStock, t)!,
      navUnselected: Color.lerp(navUnselected, other.navUnselected, t)!,
    );
  }
}
