import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/core/utils/price_formatter.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_state.dart';
import 'package:nova_store/features/wish_list/presentation/widgets/wish_list_button.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    context.read<WishlistCubit>().getWishlist();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Wishlist'), centerTitle: true),
      body: BlocBuilder<WishlistCubit, WishlistState>(
        builder: (context, state) {
          if (state is WishlistUnauthorizedState) {
            return _Message(
              text: 'Please sign in first',
              label: 'Sign In',
              onPressed: () async {
                await Navigator.pushNamed(context, RouteName.login);
                if (context.mounted) {
                  context.read<WishlistCubit>().getWishlist();
                }
              },
            );
          }
          if (state is WishlistErrorState) {
            return _Message(
              text: state.message,
              label: 'Retry',
              onPressed: () => context.read<WishlistCubit>().getWishlist(),
            );
          }
          if (state is WishlistSuccessState) {
            if (state.products.isEmpty) {
              return Center(
                child: Text(
                  'Your wishlist is empty',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: state.products.length,
              separatorBuilder: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(),
              ),
              itemBuilder: (_, i) => _WishlistTile(product: state.products[i]),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _WishlistTile extends StatelessWidget {
  final ProductEntity product;
  const _WishlistTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = NovaColors.of(context);

    return InkWell(
      borderRadius: AppRadius.card,
      onTap: () => Navigator.pushNamed(
        context,
        RouteName.productDetails,
        arguments: product,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadius.card,
            child: Container(
              width: 88,
              height: 104,
              color: colors.imagePlaceholder,
              child: Image.network(
                product.imageCover,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(
                  Icons.image_not_supported_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                NovaPrice(
                  price: PriceFormatter.egp(product.price),
                  oldPrice: product.hasDiscount
                      ? PriceFormatter.egp(product.oldPrice!)
                      : null,
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.secondary,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.straighten, size: 16),
                  label: Text(
                    product.inStock ? 'Choose Size & Color' : 'Out of stock',
                  ),
                  onPressed: product.inStock
                      ? () => Navigator.pushNamed(
                          context,
                          RouteName.productDetails,
                          arguments: product,
                        )
                      : null,
                ),
              ],
            ),
          ),
          WishlistButton(productId: product.id),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final String label;
  final VoidCallback onPressed;

  const _Message({
    required this.text,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: AppSpacing.page,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 180,
              child: ElevatedButton(onPressed: onPressed, child: Text(label)),
            ),
          ],
        ),
      ),
    );
  }
}
