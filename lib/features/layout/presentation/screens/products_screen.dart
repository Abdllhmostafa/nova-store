import 'package:flutter/material.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/presentation/widgets/product_grid.dart';

class ProductsScreen extends StatelessWidget {
  final String title;
  final List<ProductEntity> products;
  final void Function(ProductEntity)? onProductTap;

  const ProductsScreen({
    super.key,
    required this.title,
    required this.products,
    this.onProductTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: products.isEmpty
          ? Center(
              child: Text(
                'No products in this category',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : ProductsGrid(products: products, onProductTap: onProductTap),
    );
  }
}
