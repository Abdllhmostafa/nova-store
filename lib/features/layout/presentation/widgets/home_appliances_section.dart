import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/core/utils/price_formatter.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/home_state.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';
import 'package:nova_store/features/wish_list/presentation/widgets/wish_list_button.dart';

class HomeAppliancesSection extends StatelessWidget {
  const HomeAppliancesSection({super.key});

  String? _discountLabel(ProductEntity p) {
    if (!p.hasDiscount) return null;
    final pct = (((p.oldPrice! - p.price) / p.oldPrice!) * 100).round();
    return pct > 0 ? '-$pct%' : null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final isLoading = state is HomeLoadingState;
        final products = state is HomeSuccessState
            ? state.products
            : const <ProductEntity>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppSpacing.page,
              child: Text('FEATURED STYLES', style: theme.textTheme.headlineSmall),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 278,
              child: isLoading
                  ? _buildLoadingList(context)
                  : products.isNotEmpty
                  ? _buildProductsList(context, products)
                  : state is HomeErrorState
                  ? _buildErrorState(context, state.message)
                  : Center(
                      child: Text(
                        'No products available right now',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: 140,
              child: ElevatedButton(
                onPressed: () => context.read<HomeCubit>().getProducts(),
                child: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsList(
    BuildContext context,
    List<ProductEntity> products,
  ) {
    final theme = Theme.of(context);
    final colors = NovaColors.of(context);

    return ListView.separated(
      padding: AppSpacing.page,
      scrollDirection: Axis.horizontal,
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.gridGap),
      itemBuilder: (context, index) {
        final product = products[index];
        final discount = _discountLabel(product);

        return InkWell(
          onTap: () => Navigator.pushNamed(
            context,
            RouteName.productDetails,
            arguments: product,
          ),
          borderRadius: AppRadius.card,
          child: SizedBox(
            width: 168,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadius.card,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: colors.imagePlaceholder,
                          child: Image.network(
                            product.imageCover,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: NovaLoadingWidget(
                                  height: 16,
                                  useBadge: true,
                                ),
                              );
                            },
                            errorBuilder: (_, _, _) => Icon(
                              Icons.image_not_supported_outlined,
                              color: theme.colorScheme.onSurfaceVariant,
                              size: 32,
                            ),
                          ),
                        ),
                        if (discount != null)
                          Positioned(
                            top: AppSpacing.sm,
                            left: AppSpacing.sm,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.discountBackground,
                                borderRadius: AppRadius.xsAll,
                              ),
                              child: Text(
                                discount,
                                style: AppPriceStyles.discount(
                                  colors.discountForeground,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: AppSpacing.sm,
                          right: AppSpacing.sm,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface.withValues(
                                alpha: 0.9,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: WishlistButton(
                              productId: product.id,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xxs),
                NovaPrice(
                  price: PriceFormatter.egp(product.price),
                  oldPrice: product.hasDiscount
                      ? PriceFormatter.egp(product.oldPrice!)
                      : null,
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
      padding: AppSpacing.page,
      scrollDirection: Axis.horizontal,
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.gridGap),
      itemBuilder: (context, index) {
        return SizedBox(
          width: 168,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.imagePlaceholder,
                    borderRadius: AppRadius.card,
                  ),
                  child: const Center(
                    child: NovaLoadingWidget(height: 18, useBadge: true),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 120,
                height: 12,
                decoration: BoxDecoration(
                  color: colors.imagePlaceholder,
                  borderRadius: AppRadius.xsAll,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Container(
                width: 72,
                height: 12,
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
