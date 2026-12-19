import 'package:flutter/material.dart';

import '../app_radius.dart';
import '../app_semantic_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

/// A price row: current price, optional struck-through original, optional
/// discount badge.
///
/// The strings arrive already formatted, so the widget never guesses your
/// currency or your number format. They are laid out left to right by default,
/// because "899 EGP" inside an Arabic page would otherwise render as "EGP 899"
/// once the bidi algorithm reorders the number and the currency. Pass
/// [textDirection] if your prices are written the other way.
///
/// With prices stored as integer piasters the caller does the division:
///
/// ```dart
/// NovaPrice(
///   price: '${(product.price / 100).round()} EGP',
///   oldPrice: product.oldPrice == null
///       ? null
///       : '${(product.oldPrice! / 100).round()} EGP',
///   discountLabel: '-30%',
/// )
/// ```
class NovaPrice extends StatelessWidget {
  const NovaPrice({
    super.key,
    required this.price,
    this.oldPrice,
    this.discountLabel,
    this.large = false,
    this.textDirection = TextDirection.ltr,
  });

  final String price;
  final String? oldPrice;
  final String? discountLabel;
  final bool large;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    final NovaColors colors = NovaColors.of(context);

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xxs,
      children: <Widget>[
        Text(
          price,
          textDirection: textDirection,
          style: AppPriceStyles.current(colors.price, large: large),
        ),
        if (oldPrice != null)
          Text(
            oldPrice!,
            textDirection: textDirection,
            style: AppPriceStyles.original(colors.priceOriginal),
          ),
        if (discountLabel != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: colors.discountBackground,
              borderRadius: AppRadius.xsAll,
            ),
            child: Text(
              discountLabel!,
              textDirection: textDirection,
              style: AppPriceStyles.discount(colors.discountForeground),
            ),
          ),
      ],
    );
  }
}
