import 'package:flutter/material.dart';
import 'package:nova_store/core/theme/theme.dart';

class HomeSearchBar extends StatelessWidget {
  final VoidCallback? onTap;

  const HomeSearchBar({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: AppSpacing.page,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.control,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.inputDecorationTheme.fillColor ??
                scheme.surfaceContainerLow,
            borderRadius: AppRadius.control,
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: scheme.onSurfaceVariant, size: 20),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Search shirts, trousers, jackets...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
