import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: products.isEmpty
          ? Center(
              child: Text(
                'no products on this category',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            )
          : ProductsGrid(products: products, onProductTap: onProductTap),
    );
  }
}
