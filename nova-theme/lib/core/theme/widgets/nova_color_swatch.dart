import 'package:flutter/material.dart';

/// A colour swatch for the product page. Selected gets a ring around it.
class NovaColorSwatch extends StatelessWidget {
  const NovaColorSwatch({
    super.key,
    required this.color,
    this.selected = false,
    this.onTap,
    this.size = 26,
  });

  final Color color;
  final bool selected;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size + 8,
          height: size + 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 1.4,
            ),
          ),
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: scheme.outline),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
