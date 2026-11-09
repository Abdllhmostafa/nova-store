import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/home_state.dart';
import 'package:nova_store/features/wish_list/presentation/widgets/wish_list_button.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';

class HomeAppliancesSection extends StatefulWidget {
  const HomeAppliancesSection({super.key});

  @override
  State<HomeAppliancesSection> createState() => _HomeAppliancesSectionState();
}

class _HomeAppliancesSectionState extends State<HomeAppliancesSection> {
  final Set<String> _favoriteProductIds = {};

  final List<Map<String, dynamic>> _fallbackAppliances = [
    {
      'id': 'appliance_1',
      'title': 'Front Load Washing Machine',
      'imageUrl':
          'https://images.unsplash.com/photo-1626806787461-102c1bfaaea1?w=600&q=80',
      'price': 12500,
    },
    {
      'id': 'appliance_2',
      'title': 'Stainless Steel Gas Cooktop',
      'imageUrl':
          'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?w=600&q=80',
      'price': 8900,
    },
    {
      'id': 'appliance_3',
      'title': 'Steam Iron with Nonstick Soleplate',
      'imageUrl':
          'https://images.unsplash.com/photo-1584269600464-37b1b58a9fe7?w=600&q=80',
      'price': 950,
    },
    {
      'id': 'appliance_4',
      'title': 'Smart Microwave Oven',
      'imageUrl':
          'https://images.unsplash.com/photo-1585659722983-3a675dabf23d?w=600&q=80',
      'price': 4200,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        List<ProductEntity> products = [];
        bool isLoading = state is HomeLoadingState;

        if (state is HomeSuccessState) {
          products = state.products;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header: "Home Appliance"
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                "Home Appliance",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 14.h),

            // Horizontal List of Product Cards
            SizedBox(
              height: 175.h,
              child: isLoading
                  ? _buildLoadingList()
                  : products.isNotEmpty
                  ? _buildProductsList(products)
                  : _buildFallbackList(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductsList(List<ProductEntity> products) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      scrollDirection: Axis.horizontal,
      itemCount: products.length,
      separatorBuilder: (context, index) => SizedBox(width: 14.w),
      itemBuilder: (context, index) {
        final product = products[index];

        return InkWell(
          onTap: () => Navigator.pushNamed(
            context,
            RouteName.productDetails,
            arguments: product,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              width: 155.w,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Product Cover Image
                  Positioned.fill(
                    child: Image.network(
                      product.imageCover,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: NovaLoadingWidget(height: 16, useBadge: true),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.black38,
                          size: 40,
                        ),
                      ),
                    ),
                  ),

                  // Gradient Overlay for Title and Price Readability
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            "${product.price} EGP",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Favorite Heart Button in Top Right
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: WishlistButton(productId: product.id, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFallbackList() {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      scrollDirection: Axis.horizontal,
      itemCount: _fallbackAppliances.length,
      separatorBuilder: (context, index) => SizedBox(width: 14.w),
      itemBuilder: (context, index) {
        final item = _fallbackAppliances[index];
        final id = item['id'] as String;
        final bool isFav = _favoriteProductIds.contains(id);

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 155.w,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    item['imageUrl'] as String,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: NovaLoadingWidget(height: 16, useBadge: true),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.kitchen,
                        color: Colors.black,
                        size: 48,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isFav) {
                          _favoriteProductIds.remove(id);
                        } else {
                          _favoriteProductIds.add(id);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border_rounded,
                        size: 18,
                        color: isFav ? Colors.red : Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingList() {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      scrollDirection: Axis.horizontal,
      itemCount: 4,
      separatorBuilder: (context, index) => SizedBox(width: 14.w),
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 155.w,
            color: Colors.grey.shade200,
            child: const Center(
              child: NovaLoadingWidget(height: 18, useBadge: true),
            ),
          ),
        );
      },
    );
  }
}
