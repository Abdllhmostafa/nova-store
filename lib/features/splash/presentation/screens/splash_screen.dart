import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nova_store/core/constants/app_assets.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/features/layout/presentation/screens/layout_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String wordmarkHeroTag = 'nova_wordmark';
  static const double wordmarkAspectRatio = 745 / 95;
  static const double _splashWordmarkHeight = 36;
  static const Duration _transitionDuration = Duration(milliseconds: 600);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 1400), _goToHome);
  }

  void _goToHome() {
    if (!mounted || _navigated) return;
    _navigated = true;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: RouteName.layout),
        transitionDuration: SplashScreen._transitionDuration,
        reverseTransitionDuration: SplashScreen._transitionDuration,
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LayoutScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );
          return FadeTransition(opacity: curved, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const width =
        SplashScreen._splashWordmarkHeight * SplashScreen.wordmarkAspectRatio;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Hero(
              tag: SplashScreen.wordmarkHeroTag,
              createRectTween: (begin, end) =>
                  RectTween(begin: begin, end: end),
              flightShuttleBuilder: (
                flightContext,
                animation,
                flightDirection,
                fromHeroContext,
                toHeroContext,
              ) {
                final targetColor =
                    Theme.of(toHeroContext).colorScheme.onSurface;
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, _) {
                    final t = Curves.easeInOutCubic.transform(animation.value);
                    return Image.asset(
                      AppAssets.novaLogoBannerTransparent,
                      fit: BoxFit.contain,
                      color: Color.lerp(AppColors.ink, targetColor, t),
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.high,
                    );
                  },
                );
              },
              child: SizedBox(
                width: width,
                height: SplashScreen._splashWordmarkHeight,
                child: Image.asset(
                  AppAssets.novaLogoBannerTransparent,
                  fit: BoxFit.contain,
                  color: AppColors.ink,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
