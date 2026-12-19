import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/features/layout/presentation/widgets/nova_loading_widget.dart';

class HomeBannerSlider extends StatefulWidget {
  const HomeBannerSlider({super.key});

  @override
  State<HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<HomeBannerSlider> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  Timer? _timer;

  static const List<Map<String, String>> _banners = [
    {
      'title': 'NEW\nSHIRTS',
      'subtitle': 'Crisp Oxford & Linen essentials',
      'buttonText': 'Shop Now',
      'categoryId': 'shirts',
      'categoryName': 'Shirts',
      'imageUrl':
          'https://images.pexels.com/photos/8483487/pexels-photo-8483487.jpeg?auto=compress&cs=tinysrgb&w=900',
    },
    {
      'title': 'UP TO\n25% OFF',
      'subtitle': 'Outerwear built for the season',
      'buttonText': 'Explore',
      'categoryId': 'outerwear',
      'categoryName': 'Outerwear',
      'imageUrl':
          'https://images.pexels.com/photos/5418892/pexels-photo-5418892.jpeg?auto=compress&cs=tinysrgb&w=900',
    },
    {
      'title': 'FRESH\nDRESSES',
      'subtitle': 'Effortless fits in new colors',
      'buttonText': 'Shop Now',
      'categoryId': 'dresses',
      'categoryName': 'Dresses',
      'imageUrl':
          'https://images.pexels.com/photos/7219679/pexels-photo-7219679.jpeg?auto=compress&cs=tinysrgb&w=900',
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController.hasClients) {
        final nextIndex = (_currentIndex + 1) % _banners.length;
        _pageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = NovaColors.of(context);

    return Padding(
      padding: AppSpacing.page,
      child: SizedBox(
        height: 184,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _banners.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                final banner = _banners[index];
                return ClipRRect(
                  borderRadius: AppRadius.card,
                  child: Container(
                    color: AppColors.grey900,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          banner['imageUrl']!,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return ColoredBox(
                              color: colors.imagePlaceholder,
                              child: const Center(
                                child: NovaLoadingWidget(
                                  height: 20,
                                  useBadge: true,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(
                              Icons.checkroom,
                              size: 64,
                              color: AppColors.grey500,
                            ),
                          ),
                        ),
                        // Dark scrim for crisp white editorial text over photos
                        ColoredBox(
                          color: AppColors.black.withValues(alpha: 0.48),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SingleChildScrollView(
                              physics: const NeverScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    banner['title']!,
                                    style: theme.textTheme.displaySmall?.copyWith(
                                      color: AppColors.white,
                                      height: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    banner['subtitle']!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.white.withValues(
                                        alpha: 0.88,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pushNamed(
                                      context,
                                      RouteName.productsScreen,
                                      arguments: {
                                        'categoryId': banner['categoryId']!,
                                        'categoryName': banner['categoryName']!,
                                      },
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.white,
                                      foregroundColor: AppColors.black,
                                      minimumSize: const Size(0, 38),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.lg,
                                        vertical: AppSpacing.sm,
                                      ),
                                    ),
                                    child: Text(banner['buttonText']!),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned(
              bottom: AppSpacing.md,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _banners.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _currentIndex == index ? 20 : 6,
                    height: 3,
                    decoration: BoxDecoration(
                      color: _currentIndex == index
                          ? AppColors.white
                          : AppColors.white.withValues(alpha: 0.45),
                      borderRadius: AppRadius.xsAll,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
