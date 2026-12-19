import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/constants/app_assets.dart';
import 'package:nova_store/core/di/injection.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/features/auth/domain/repos/auth_repo.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_state.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/layout/presentation/widgets/home_appliances_section.dart';
import 'package:nova_store/features/layout/presentation/widgets/home_banner_slider.dart';
import 'package:nova_store/features/layout/presentation/widgets/home_categories_section.dart';
import 'package:nova_store/features/layout/presentation/widgets/home_search_bar.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({super.key});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  bool isLoggedIn = false;
  StreamSubscription<bool>? _authSubscription;

  @override
  void initState() {
    super.initState();
    final authRepo = getIt<AuthRepo>();
    isLoggedIn = authRepo.isLoggedIn;
    _authSubscription = authRepo.authStateChanges.listen((signedIn) {
      if (!mounted) return;
      setState(() => isLoggedIn = signedIn);
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _logout() async {
    await context.read<AuthCubit>().logout();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Logged out successfully'),
        backgroundColor: NovaColors.of(context).lowStock,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Hero(
          tag: 'nova_wordmark',
          createRectTween: (begin, end) => RectTween(begin: begin, end: end),
          child: SizedBox(
            height: 24,
            width: 24 * (745 / 95),
            child: Image.asset(
              AppAssets.novaLogoBannerTransparent,
              fit: BoxFit.contain,
              color: scheme.onSurface,
              gaplessPlayback: true,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, RouteName.cart),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
      drawer: Drawer(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        backgroundColor: scheme.surface,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xxl,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Image.asset(
                    AppAssets.novaLogoBannerTransparent,
                    height: 28,
                    fit: BoxFit.contain,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),
              _drawerItem(
                context: context,
                icon: Icons.home_outlined,
                title: 'Home',
                onTap: () {
                  context.read<HomeCubit>().clearCategoryFilter();
                  Navigator.pop(context);
                },
              ),
              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: Icon(Icons.grid_view_outlined, color: scheme.onSurface),
                  title: Text('Categories', style: theme.textTheme.titleMedium),
                  iconColor: scheme.onSurface,
                  collapsedIconColor: scheme.onSurface,
                  childrenPadding: const EdgeInsets.only(left: AppSpacing.lg),
                  children: [
                    BlocBuilder<CategoriesCubit, CategoriesState>(
                      builder: (context, state) {
                        if (state is CategoriesLoadingState) {
                          return const Padding(
                            padding: EdgeInsets.all(AppSpacing.xl),
                            child: Center(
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
                                  borderRadius: AppRadius.control,
                                  child: Image.network(
                                    category.imageUrl,
                                    width: 36,
                                    height: 36,
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                          if (loadingProgress == null) {
                                            return child;
                                          }
                                          return const SizedBox(
                                            width: 36,
                                            height: 36,
                                            child: Center(
                                              child: NovaLoadingWidget(
                                                height: 10,
                                                useBadge: false,
                                              ),
                                            ),
                                          );
                                        },
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.checkroom,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  category.name,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                onTap: () {
                                  Navigator.pop(context);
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
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Text(
                              state.message,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.error,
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
                context: context,
                icon: Icons.favorite_border_rounded,
                title: 'Wishlist',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, RouteName.wishlist);
                },
              ),
              _drawerItem(
                context: context,
                icon: Icons.shopping_bag_outlined,
                title: 'Cart',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, RouteName.cart);
                },
              ),
              _drawerItem(
                context: context,
                icon: Icons.person_outline_rounded,
                title: 'Profile',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, RouteName.profile);
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(),
              ),
              _drawerItem(
                context: context,
                icon: isLoggedIn ? Icons.logout_rounded : Icons.login_rounded,
                title: isLoggedIn ? 'Sign Out' : 'Sign In',
                color: isLoggedIn ? scheme.error : scheme.onSurface,
                onTap: () {
                  if (isLoggedIn) {
                    _logout();
                  } else {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, RouteName.login);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      body: Builder(
        builder: (scaffoldContext) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                HomeSearchBar(
                  onTap: () => Navigator.pushNamed(context, RouteName.search),
                ),
                const SizedBox(height: AppSpacing.lg),
                const HomeBannerSlider(),
                const SizedBox(height: AppSpacing.sectionGap),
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
                const SizedBox(height: AppSpacing.sectionGap),
                const HomeAppliancesSection(),
                const SizedBox(height: AppSpacing.sectionGap),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _drawerItem({
  required BuildContext context,
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  Color? color,
}) {
  final theme = Theme.of(context);
  final fg = color ?? theme.colorScheme.onSurface;

  return ListTile(
    leading: Icon(icon, color: fg),
    title: Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(color: fg),
    ),
    onTap: onTap,
  );
}
