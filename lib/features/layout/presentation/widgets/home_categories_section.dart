import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/features/layout/domain/entity/categories_entity.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_state.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';

class HomeCategoriesSection extends StatelessWidget {
  final VoidCallback? onViewAllTap;
  final Function(CategoryEntity)? onCategoryTap;

  const HomeCategoriesSection({
    super.key,
    this.onViewAllTap,
    this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.page,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('CATEGORIES', style: theme.textTheme.headlineSmall),
              TextButton(
                onPressed: onViewAllTap ?? () {},
                style: TextButton.styleFrom(
                  foregroundColor: scheme.secondary,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                ),
                child: const Text('View all'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 112,
          child: BlocBuilder<CategoriesCubit, CategoriesState>(
            builder: (context, state) {
              if (state is CategoriesLoadingState) {
                return _buildLoadingList(context);
              } else if (state is CategoriesSuccessState &&
                  state.categories.isNotEmpty) {
                return _buildCategoryList(context, state.categories);
              } else if (state is CategoriesErrorState) {
                return Center(
                  child: TextButton.icon(
                    onPressed: () =>
                        context.read<CategoriesCubit>().getCategories(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry loading categories'),
                  ),
                );
              }
              return Center(
                child: Text(
                  'No categories available',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryList(
    BuildContext context,
    List<CategoryEntity> categories,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = NovaColors.of(context);

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: AppSpacing.page,
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (context, index) {
        final category = categories[index];
        return GestureDetector(
          onTap: () => onCategoryTap?.call(category),
          child: SizedBox(
            width: 80,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: AppRadius.card,
                  child: Container(
                    width: 76,
                    height: 76,
                    color: colors.imagePlaceholder,
                    child: Image.network(
                      category.imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: NovaLoadingWidget(height: 12, useBadge: true),
                        );
                      },
                      errorBuilder: (_, _, _) => Icon(
                        Icons.checkroom,
                        color: scheme.onSurfaceVariant,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingList(BuildContext context) {
    final colors = NovaColors.of(context);

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: AppSpacing.page,
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (context, index) {
        return SizedBox(
          width: 80,
          child: Column(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: colors.imagePlaceholder,
                  borderRadius: AppRadius.card,
                ),
                child: const Center(
                  child: NovaLoadingWidget(height: 14, useBadge: true),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 56,
                height: 10,
                decoration: BoxDecoration(
                  color: colors.imagePlaceholder,
                  borderRadius: AppRadius.xsAll,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
