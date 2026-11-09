import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/features/layout/domain/entity/categories_entity.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_state.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';

class HomeCategoriesSection extends StatelessWidget {
  final VoidCallback? onViewAllTap;
  final Function(CategoryEntity)? onCategoryTap;

  const HomeCategoriesSection({
    super.key,
    this.onViewAllTap,
    this.onCategoryTap,
  });

  // Fallback static categories matching the design screenshot
  static final List<CategoryEntity> _staticCategories = [
    CategoryEntity(
      id: '1',
      name: "Women's\nfashion",
      image:
          'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=300&q=80',
    ),
    CategoryEntity(
      id: '2',
      name: "Beauty",
      image:
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=300&q=80',
    ),
    CategoryEntity(
      id: '3',
      name: "men's\nfashion",
      image:
          'https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=300&q=80',
    ),
    CategoryEntity(
      id: '4',
      name: "Headphones",
      image:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=300&q=80',
    ),
    CategoryEntity(
      id: '5',
      name: "Laptops &\nElectronics",
      image:
          'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=300&q=80',
    ),
    CategoryEntity(
      id: '6',
      name: "Skincare",
      image:
          'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=300&q=80',
    ),
    CategoryEntity(
      id: '7',
      name: "Baby &\nToys",
      image:
          'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?w=300&q=80',
    ),
    CategoryEntity(
      id: '8',
      name: "Camera",
      image:
          'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=300&q=80',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header: "Categories" + "view all"
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Categories",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: onViewAllTap ?? () {},
                child: Text(
                  "view all",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),

        // Categories Grid (2 Rows Scrolling Horizontally)
        SizedBox(
          height: 245.h,
          child: BlocBuilder<CategoriesCubit, CategoriesState>(
            builder: (context, state) {
              if (state is CategoriesLoadingState) {
                return _buildLoadingGrid();
              } else if (state is CategoriesSuccessState &&
                  state.categories.isNotEmpty) {
                return _buildCategoryGrid(state.categories);
              } else {
                // Fallback to static categories if offline or empty
                return _buildCategoryGrid(_staticCategories);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid(List<CategoryEntity> categories) {
    return GridView.builder(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14.h,
        crossAxisSpacing: 12.w,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return GestureDetector(
          onTap: () {
            if (onCategoryTap != null) {
              onCategoryTap!(category);
              print('no answer');
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Selected category: ${category.name}'),
                  duration: const Duration(seconds: 1),
                ),
              );
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Circular Image
              Container(
                width: 72.r,
                height: 72.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade100,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.network(
                    category.image,
                    width: 72.r,
                    height: 72.r,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: NovaLoadingWidget(height: 12, useBadge: true),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.category,
                        color: Colors.black,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              // Category Name
              SizedBox(
                width: 80.w,
                child: Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingGrid() {
    return GridView.builder(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: 8,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14.h,
        crossAxisSpacing: 12.w,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        return Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade200,
              ),
              child: const Center(
                child: NovaLoadingWidget(height: 14, useBadge: true),
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              width: 50.w,
              height: 10.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(5.r),
              ),
            ),
          ],
        );
      },
    );
  }
}
