import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/routes/route_name.dart';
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

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final images = p.images.isNotEmpty ? p.images : [p.imageCover];
    final hasDiscount =
        p.priceAfterDiscount != null && p.priceAfterDiscount! < p.price;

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
              persist: false,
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
            const SnackBar(content: Text('sign in first !')),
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
                    if (p.brandName != null)
                      Text(
                        p.brandName!,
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
                          '${p.ratingsAverage} (${p.ratingsQuantity})',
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
                          '${hasDiscount ? p.priceAfterDiscount : p.price} EGP',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (hasDiscount) ...[
                          SizedBox(width: 8.w),
                          Text(
                            '${p.price} EGP',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16.sp,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      p.quantity > 0
                          ? 'In stock (${p.quantity})'
                          : 'Out of stock',
                      style: TextStyle(
                        color: p.quantity > 0 ? Colors.green : Colors.red,
                        fontSize: 14.sp,
                      ),
                    ),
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
                  p.quantity > 0 ? 'Add to Cart' : 'Out of stock',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                onPressed: p.quantity > 0
                    ? () => context.read<CartCubit>().addToCart(p.id)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
