import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/routes/route_name.dart';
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('My Wishlist'),
        centerTitle: true,
      ),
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
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: EdgeInsets.all(16.r),
              itemCount: state.products.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (_, i) => _WishlistTile(product: state.products[i]),
            );
          }
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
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
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => Navigator.pushNamed(
        context,
        RouteName.productDetails,
        arguments: product,
      ),
      child: Container(
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Container(
                width: 90.r,
                height: 90.r,
                color: Colors.grey.shade100,
                child: Image.network(
                  product.imageCover,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    PriceFormatter.egp(product.price),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.straighten, size: 18),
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            onPressed: onPressed,
            child: Text(label),
          ),
        ],
      ),
    );
  }
}
