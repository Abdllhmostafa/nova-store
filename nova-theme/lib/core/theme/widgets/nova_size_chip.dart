import 'package:flutter/material.dart';

import '../app_radius.dart';
import '../app_semantic_colors.dart';
import '../app_spacing.dart';

/// A size chip: S, M, L, XL. Selected is filled, sold out is struck through
/// and cannot be tapped.
///
/// The chip sizes itself to its label, so four of them fit inside a 173pt
/// product card. Put them in a [Wrap] with 4pt spacing and they will wrap on
/// their own when a card is narrower than that.
class NovaSizeChip extends StatelessWidget {
  const NovaSizeChip({
    super.key,
    required this.label,
    this.selected = false,
    this.soldOut = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final bool soldOut;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final NovaColors colors = NovaColors.of(context);
    final bool enabled = !soldOut && onTap != null;

    final Color background = selected ? colors.chipSelectedBackground : Colors.transparent;
    final Color foreground = soldOut
        ? colors.outOfStock
        : selected
            ? colors.chipSelectedForeground
            : theme.colorScheme.onSurface;
    final Color border = selected ? colors.chipSelectedBackground : colors.chipBorder;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: AppRadius.control,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 34, minHeight: 40),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: AppRadius.control,
              border: Border.all(color: border, width: selected ? 1.4 : 1),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                    decoration: soldOut ? TextDecoration.lineThrough : null,
                    decorationColor: foreground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
