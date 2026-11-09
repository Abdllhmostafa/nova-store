import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/constants/app_assets.dart';
import 'package:nova_store/core/helper/secure_storage_helper.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/features/auth/data/data_source/auth_local_data_source.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_state.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/layout/presentation/widgets/home_appliances_section.dart';
import 'package:nova_store/features/layout/presentation/widgets/home_banner_slider.dart';
import 'package:nova_store/features/layout/presentation/widgets/home_categories_section.dart';
import 'package:nova_store/features/layout/presentation/widgets/home_search_bar.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({super.key});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  bool isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
    // Fetch categories and products on screen initialization
    context.read<CategoriesCubit>().getCategories();
    context.read<HomeCubit>().getProducts();
  }

  Future<void> checkLoginStatus() async {
    final token = await SecureStorageHelper.getData(key: StorageKeys.token);
    if (!mounted) return;
    setState(() => isLoggedIn = token != null && token.isNotEmpty);
  }

  Future<void> logout() async {
    await SecureStorageHelper.clearAll();
    if (!mounted) return;
    setState(() {
      isLoggedIn = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Logged out successfully'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          AppAssets.novaLogoBanner,
          height: 28.h,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
      ),
      drawer: Drawer(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        backgroundColor: Colors.black,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.black),
              child: Center(
                child: Image.asset(
                  AppAssets.novaLogoBanner,
                  height: 38.h,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            _drawerItem(
              icon: Icons.home_filled,
              title: 'Home',
              onTap: () {
                context.read<HomeCubit>().clearCategoryFilter();
                Navigator.pop(context);
              },
            ),

            // Categories (مقفولة، بتفتح بالسهم)
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                leading: Icon(
                  Icons.category_rounded,
                  size: 26.r,
                  color: Colors.white,
                ),
                title: Text(
                  'Categories',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                iconColor: Colors.white,
                collapsedIconColor: Colors.white,
                childrenPadding: EdgeInsets.only(left: 16.w),
                children: [
                  BlocBuilder<CategoriesCubit, CategoriesState>(
                    builder: (context, state) {
                      if (state is CategoriesLoadingState) {
                        return Padding(
                          padding: EdgeInsets.all(20.r),
                          child: const Center(
                            child: NovaLoadingWidget(
                              height: 20,
                              useBadge: false,
                            ),
                          ),
                        );
                      }
                      if (state is CategoriesSuccessState) {
                        return Column(
                          children: state.categories.map((category) {
                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(20.r),
                                child: Image.network(
                                  category.image,
                                  width: 35.r,
                                  height: 35.r,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return const Center(
                                      child: NovaLoadingWidget(
                                        height: 10,
                                        useBadge: false,
                                      ),
                                    );
                                  },
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.category,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              title: Text(
                                category.name,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                ),
                              ),
                              onTap: () {
                                Navigator.pop(context); // يقفل الـ drawer
                                Navigator.pushNamed(
                                  context,
                                  RouteName.productsScreen,
                                  arguments: {
                                    'categoryId': category.id,
                                    'categoryName': category.name,
                                  },
                                );
                              },
                            );
                          }).toList(),
                        );
                      }
                      if (state is CategoriesErrorState) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            state.message,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),

            _drawerItem(
              icon: Icons.favorite_border_rounded,
              title: 'Wishlist',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, RouteName.wishlist);
              },
            ),
            _drawerItem(
              icon: Icons.shopping_cart_outlined,
              title: 'Cart',
              onTap: () {
                Navigator.pop(context); // يقفل الـ drawer
                Navigator.pushNamed(context, RouteName.cart);
              },
            ),
            _drawerItem(
              icon: Icons.person_outline_rounded,
              title: 'Profile',
              onTap: () async {
                Navigator.pop(context);
                await Navigator.pushNamed(context, RouteName.profile);
                checkLoginStatus(); // لو عمل Sign Out من جوه الـ Profile
              },
            ),

            const Divider(color: Colors.grey, thickness: 0.5),

            _drawerItem(
              icon: isLoggedIn ? Icons.logout_rounded : Icons.login_rounded,
              title: isLoggedIn ? 'Sign Out' : 'Sign In',
              color: isLoggedIn ? Colors.red : Colors.white,
              onTap: () async {
                if (isLoggedIn) {
                  await logout();
                  if (context.mounted) {
                    context.read<CartCubit>().reset();
                    context.read<WishlistCubit>().reset();

                    Navigator.pop(context);
                  }
                } else {
                  await Navigator.pushNamed(context, RouteName.login);
                  checkLoginStatus();
                }
              },
            ),
          ],
        ),
      ),
      body: Builder(
        builder: (scaffoldContext) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8.h),

                HomeSearchBar(
                  onTap: () => Navigator.pushNamed(context, RouteName.search),
                  onCartTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Shopping Cart'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                SizedBox(height: 16.h),

                const HomeBannerSlider(),
                SizedBox(height: 24.h),

                HomeCategoriesSection(
                  onViewAllTap: () {
                    Scaffold.of(scaffoldContext).openDrawer();
                  },
                  onCategoryTap: (category) {
                    Navigator.pushNamed(
                      context,
                      RouteName.productsScreen,
                      arguments: {
                        'categoryId': category.id,
                        'categoryName': category.name,
                      },
                    );
                  },
                ),
                SizedBox(height: 24.h),

                const HomeAppliancesSection(),
                SizedBox(height: 28.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _drawerItem({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  Color color = Colors.white,
}) {
  return ListTile(
    leading: Icon(icon, size: 26.r, color: color),
    title: Text(
      title,
      style: TextStyle(color: color, fontSize: 18.sp, fontWeight: FontWeight.bold),
    ),
    onTap: onTap,
  );
}
