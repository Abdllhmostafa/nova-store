import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/routes/route_name.dart';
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
      final exact = p.findVariant(_selectedSize!, _selectedColor!);
      if (exact != null) return exact;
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

  void _addToCart() {
    final p = widget.product;
    final variant = _selectedVariant;

    if (variant == null) {
      final fallbackSku = p.id;
      context.read<CartCubit>().addToCart(
        CartItemEntity(
          sku: fallbackSku,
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
    final p = widget.product;
    final images = p.images.isNotEmpty ? p.images : [p.imageCover];
    final hasDiscount = p.hasDiscount;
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
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'View cart',
                textColor: Colors.white,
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
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: WishlistButton(
                productId: p.id,
                inactiveColor: Colors.white,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.shopping_cart_outlined),
              onPressed: () => Navigator.pushNamed(context, RouteName.cart),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 320.h,
                child: PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => Image.network(
                    images[i],
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: NovaLoadingWidget(height: 36.h, useBadge: true),
                      );
                    },
                    errorBuilder: (_, __, ___) =>
                        const Center(child: Icon(Icons.error_outline)),
                  ),
                ),
              ),
              if (images.length > 1)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      images.length,
                      (i) => Container(
                        margin: EdgeInsets.symmetric(horizontal: 3.w),
                        width: (i == _page ? 10 : 6).w,
                        height: 6.h,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? Colors.black
                              : Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(16.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.categoryName.isNotEmpty)
                      Text(
                        p.categoryName,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    SizedBox(height: 4.h),
                    Text(
                      p.title,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 18.r),
                        SizedBox(width: 4.w),
                        Text(
                          '${p.rating} (${p.ratingCount})',
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        SizedBox(width: 16.w),
                        Text(
                          '${p.sold} sold',
                          style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Text(
                          PriceFormatter.egp(p.price),
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (hasDiscount) ...[
                          SizedBox(width: 8.w),
                          Text(
                            PriceFormatter.egp(p.oldPrice!),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16.sp,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      availableStock > 0
                          ? 'In stock ($availableStock)'
                          : 'Out of stock',
                      style: TextStyle(
                        color: availableStock > 0 ? Colors.green : Colors.red,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (p.colors.isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      Text(
                        'Color: ${_selectedColor != null ? _formatColorLabel(_selectedColor!) : ''}',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 8.h,
                        children: p.colors.map((color) {
                          final selected = color == _selectedColor;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedColor = color),
                            child: Container(
                              padding: EdgeInsets.all(2.r),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? Colors.black
                                      : Colors.grey.shade400,
                                  width: selected ? 2.5 : 1,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 14.r,
                                backgroundColor: _parseHex(
                                  _colorHexFor(color),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    if (p.sizes.isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      Text(
                        'Size',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: p.sizes.map((size) {
                          final selected = size == _selectedSize;
                          final combo = _selectedColor != null
                              ? p.findVariant(size, _selectedColor!)
                              : null;
                          final outOfStock =
                              combo != null && !combo.inStock;
                          return ChoiceChip(
                            label: Text(
                              size,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : (outOfStock
                                          ? Colors.grey
                                          : Colors.black),
                                decoration: outOfStock
                                    ? TextDecoration.lineThrough
                                    : null,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            selected: selected,
                            selectedColor: Colors.black,
                            backgroundColor: Colors.white,
                            onSelected: (_) =>
                                setState(() => _selectedSize = size),
                          );
                        }).toList(),
                      ),
                    ],
                    SizedBox(height: 16.h),
                    Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(p.description, style: TextStyle(fontSize: 14.sp)),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: SizedBox(
              height: 50.h,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: Icon(Icons.add_shopping_cart, size: 20.r),
                label: Text(
                  canAdd ? 'Add to Cart' : 'Out of stock',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                onPressed: canAdd ? _addToCart : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
