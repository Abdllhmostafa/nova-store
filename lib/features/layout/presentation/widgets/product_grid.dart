import 'package:flutter/material.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/core/utils/price_formatter.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';
import 'package:nova_store/features/wish_list/presentation/widgets/wish_list_button.dart';

class ProductsGrid extends StatelessWidget {
  final List<ProductEntity> products;
  final void Function(ProductEntity)? onProductTap;

  const ProductsGrid({super.key, required this.products, this.onProductTap});

  String? _discountLabel(ProductEntity p) {
    if (!p.hasDiscount) return null;
    final pct = (((p.oldPrice! - p.price) / p.oldPrice!) * 100).round();
    return pct > 0 ? '-$pct%' : null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = NovaColors.of(context);

    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: AppSpacing.gridGap,
        mainAxisSpacing: AppSpacing.lg,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final discount = _discountLabel(product);

        return InkWell(
          onTap: () => onProductTap?.call(product),
          borderRadius: AppRadius.card,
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
                                height: 18,
                                useBadge: true,
                              ),
                            );
                          },
                          errorBuilder: (_, _, _) => Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      if (!product.inStock)
                        Positioned(
                          top: AppSpacing.sm,
                          left: AppSpacing.sm,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.outOfStock,
                              borderRadius: AppRadius.xsAll,
                            ),
                            child: Text(
                              'OUT OF STOCK',
                              style: AppPriceStyles.badge(AppColors.white),
                            ),
                          ),
                        )
                      else if (discount != null)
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
        );
      },
    );
  }
}
