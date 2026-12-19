import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/core/utils/price_formatter.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_state.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';
import 'package:nova_store/features/wish_list/presentation/widgets/wish_list_button.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductEntity product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _page = 0;
  String? _selectedColor;
  String? _selectedSize;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (p.colors.isNotEmpty) {
      _selectedColor = p.colors.first;
    } else if (p.variants.isNotEmpty) {
      _selectedColor = p.variants.first.color;
    }

    if (p.sizes.isNotEmpty) {
      _selectedSize = p.sizes.first;
    } else if (p.variants.isNotEmpty) {
      _selectedSize = p.variants.first.size;
    }
  }

  ProductVariantEntity? get _selectedVariant {
    final p = widget.product;
    if (p.variants.isEmpty) return null;
    if (_selectedSize != null && _selectedColor != null) {
      return p.findVariant(_selectedSize!, _selectedColor!);
    }
    return null;
  }

  String _colorHexFor(String color) {
    for (final v in widget.product.variants) {
      if (v.color == color) return v.colorHex;
    }
    return '#CCCCCC';
  }

  Color _parseHex(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    final value = int.tryParse(
      cleaned.length == 6 ? 'FF$cleaned' : cleaned,
      radix: 16,
    );
    return Color(value ?? 0xFFCCCCCC);
  }

  String _formatColorLabel(String color) {
    return color
        .split('-')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  String? _discountLabel(ProductEntity p) {
    if (!p.hasDiscount) return null;
    final pct = (((p.oldPrice! - p.price) / p.oldPrice!) * 100).round();
    return pct > 0 ? '-$pct%' : null;
  }

  void _addToCart() {
    final p = widget.product;
    final variant = _selectedVariant;

    if (variant == null) {
      context.read<CartCubit>().addToCart(
        CartItemEntity(
          sku: p.id,
          productId: p.id,
          title: p.title,
          titleAr: p.titleAr,
          imageCover: p.imageCover,
          size: _selectedSize ?? '',
          color: _selectedColor ?? '',
          colorHex: '#CCCCCC',
          unitPrice: p.price,
          quantity: 1,
        ),
        maxStock: p.quantity,
      );
      return;
    }

    if (!variant.inStock) return;

    context.read<CartCubit>().addToCart(
      CartItemEntity(
        sku: variant.sku,
        productId: p.id,
        title: p.title,
        titleAr: p.titleAr,
        imageCover: p.imageCover,
        size: variant.size,
        color: variant.color,
        colorHex: variant.colorHex,
        unitPrice: p.price,
        quantity: 1,
      ),
      maxStock: variant.stock,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = NovaColors.of(context);

    final p = widget.product;
    final images = p.images.isNotEmpty ? p.images : [p.imageCover];
    final variant = _selectedVariant;
    final hasVariants = p.variants.isNotEmpty;
    final availableStock = hasVariants ? (variant?.stock ?? 0) : p.quantity;
    final canAdd = availableStock > 0 && (!hasVariants || variant != null);

    return BlocListener<CartCubit, CartState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;

        final messenger = ScaffoldMessenger.of(context);
        final navigator = Navigator.of(context);

        if (state is CartSuccessState && state.message != null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(state.message!),
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'View bag',
                onPressed: () => navigator.pushNamed(RouteName.cart),
              ),
            ),
          );
        } else if (state is CartUnauthorizedState) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Please sign in first')),
          );
          navigator.pushNamed(RouteName.login);
        } else if (state is CartErrorState) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: scheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: WishlistButton(productId: p.id),
            ),
            IconButton(
              icon: const Icon(Icons.shopping_bag_outlined),
              onPressed: () => Navigator.pushNamed(context, RouteName.cart),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 360,
                color: colors.imagePlaceholder,
                child: PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => Image.network(
                    images[i],
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: NovaLoadingWidget(height: 32, useBadge: true),
                      );
                    },
                    errorBuilder: (_, _, _) => Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              if (images.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      images.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _page ? 20 : 6,
                        height: 3,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? scheme.onSurface
                              : scheme.outline,
                          borderRadius: AppRadius.xsAll,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.categoryName.isNotEmpty)
                      Text(
                        p.categoryName.toUpperCase(),
                        style: theme.textTheme.labelSmall,
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(p.title, style: theme.textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(Icons.star, color: scheme.onSurface, size: 16),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '${p.rating} (${p.ratingCount})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Text(
                          '${p.sold} sold',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NovaPrice(
                      price: PriceFormatter.egp(p.price),
                      oldPrice: p.hasDiscount
                          ? PriceFormatter.egp(p.oldPrice!)
                          : null,
                      discountLabel: _discountLabel(p),
                      large: true,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      availableStock > 0
                          ? availableStock <= 3
                                ? 'Only $availableStock left'
                                : 'In stock ($availableStock)'
                          : 'Out of stock',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: availableStock > 0
                            ? availableStock <= 3
                                  ? colors.lowStock
                                  : colors.inStock
                            : colors.outOfStock,
                      ),
                    ),
                    if (p.colors.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        'COLOR: ${_selectedColor != null ? _formatColorLabel(_selectedColor!) : ''}',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: p.colors.map((color) {
                          return NovaColorSwatch(
                            color: _parseHex(_colorHexFor(color)),
                            selected: color == _selectedColor,
                            onTap: () => setState(() => _selectedColor = color),
                          );
                        }).toList(),
                      ),
                    ],
                    if (p.sizes.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      Text('SIZE', style: theme.textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: p.sizes.map((size) {
                          final combo = _selectedColor != null
                              ? p.findVariant(size, _selectedColor!)
                              : null;
                          return NovaSizeChip(
                            label: size,
                            selected: size == _selectedSize,
                            soldOut: combo != null && !combo.inStock,
                            onTap: () => setState(() => _selectedSize = size),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    const Divider(),
                    const SizedBox(height: AppSpacing.lg),
                    Text('DESCRIPTION', style: theme.textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Text(p.description, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.shopping_bag_outlined, size: 20),
              label: Text(canAdd ? 'Add to bag' : 'Out of stock'),
              onPressed: canAdd ? _addToCart : null,
            ),
          ),
        ),
      ),
    );
  }
}
