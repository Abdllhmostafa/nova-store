import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

  final List _banners = [
    {
      'title': 'UP TO\n25% OFF',
      'subtitle': 'For all Headphones\n& AirPods',
      'buttonText': 'Shop Now',
      'imageUrl':
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=80',
      'backgroundColor': const Color(0xFFF9D634),
    },
    {
      'title': 'UP TO\n30% OFF',
      'subtitle': 'For all Laptops\n& Electronics',
      'buttonText': 'Shop Now',
      'imageUrl':
          'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=800&q=80',
      'backgroundColor': const Color(0xFFFFE082),
    },
    {
      'title': 'HOT DEALS\n40% OFF',
      'subtitle': 'Special Offers on\nHome Appliances',
      'buttonText': 'Shop Now',
      'imageUrl':
          'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?w=800&q=80',
      'backgroundColor': const Color(0xFFFFD54F),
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
          duration: const Duration(milliseconds: 600),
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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: SizedBox(
        height: 175.h,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _banners.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final banner = _banners[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16.sp),
                  child: Container(
                    color: banner['backgroundColor'] as Color,
                    child: Stack(
                      children: [
                        // Right-side Product Image
                        Positioned(
                          right: -10,
                          top: 0,
                          bottom: 0,
                          width: MediaQuery.of(context).size.width * 0.52,
                          child: Image.network(
                            banner['imageUrl'] as String,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: NovaLoadingWidget(
                                  height: 20.h,
                                  useBadge: true,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                Center(
                                  child: Icon(
                                    Icons.headphones,
                                    size: 90.sp,
                                    color: Colors.black,
                                  ),
                                ),
                          ),
                        ),
                        // Left-side Text & CTA Button
                        Padding(
                          padding: EdgeInsets.only(
                            left: 18.0.w,
                            right: 12.0.w,
                            top: 12.0.h,
                            bottom: 12.0.h,
                          ),
                          child: Center(
                            child: SingleChildScrollView(
                              physics: const NeverScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    banner['title'] as String,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.05,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    banner['subtitle'] as String,
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      height: 1.15,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 18.w,
                                        vertical: 6.h,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      banner['buttonText'] as String,
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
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
            // Pagination Dots Indicator at bottom center
            Positioned(
              bottom: 10.h,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _banners.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    width: _currentIndex == index ? 8 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentIndex == index
                          ? Colors.black
                          : Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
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
