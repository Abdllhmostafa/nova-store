import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Categories',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: onViewAllTap ?? () {},
                child: Text(
                  'view all',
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
        SizedBox(
          height: 120.h,
          child: BlocBuilder<CategoriesCubit, CategoriesState>(
            builder: (context, state) {
              if (state is CategoriesLoadingState) {
                return _buildLoadingList();
              } else if (state is CategoriesSuccessState &&
                  state.categories.isNotEmpty) {
                return _buildCategoryList(state.categories);
              } else if (state is CategoriesErrorState) {
                return Center(
                  child: TextButton.icon(
                    onPressed: () =>
                        context.read<CategoriesCubit>().getCategories(),
                    icon: const Icon(Icons.refresh, color: Colors.black),
                    label: Text(
                      'Retry loading categories',
                      style: TextStyle(color: Colors.black, fontSize: 13.sp),
                    ),
                  ),
                );
              }
              return const Center(child: Text('No categories available'));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryList(List<CategoryEntity> categories) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: categories.length,
      separatorBuilder: (_, __) => SizedBox(width: 16.w),
      itemBuilder: (context, index) {
        final category = categories[index];
        return GestureDetector(
          onTap: () => onCategoryTap?.call(category),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                    category.imageUrl,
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
                      child: Icon(
                        Icons.checkroom,
                        color: Colors.black,
                        size: 32.sp,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6.h),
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

  Widget _buildLoadingList() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: 5,
      separatorBuilder: (_, __) => SizedBox(width: 16.w),
      itemBuilder: (context, index) {
        return Column(
          children: [
            Container(
              width: 72.r,
              height: 72.r,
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
