import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/constants/app_assets.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/widgets/nova_logo.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_state.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/home_state.dart';
import 'package:nova_store/features/layout/presentation/screens/layout_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const Duration holdDuration = Duration(milliseconds: 1000);
  static const Duration transitionDuration = Duration(milliseconds: 2200);
  static const double indicatorSize = 22;
  static const double indicatorBottomPadding = 48;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _holdDone = false;
  bool _navigated = false;
  late final bool _startedReady;

  bool _isReady(CategoriesState categories, HomeState home) {
    final categoriesSettled =
        categories is CategoriesSuccessState ||
        categories is CategoriesErrorState;
    final homeSettled = home is HomeSuccessState || home is HomeErrorState;
    return categoriesSettled && homeSettled;
  }

  @override
  void initState() {
    super.initState();
    // Touch both cubits immediately so lazy providers start loading on frame 0.
    final categoriesState = context.read<CategoriesCubit>().state;
    final homeState = context.read<HomeCubit>().state;
    _startedReady = _isReady(categoriesState, homeState);

    _timer = Timer(SplashScreen.holdDuration, () {
      _holdDone = true;
      _tryNavigate();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(
      const AssetImage(AppAssets.novaLogoBannerTransparent),
      context,
    );
  }

  void _tryNavigate() {
    if (!mounted || _navigated || !_holdDone) return;
    final categoriesState = context.read<CategoriesCubit>().state;
    final homeState = context.read<HomeCubit>().state;
    if (!_isReady(categoriesState, homeState)) return;

    setState(() => _navigated = true);
    _goToHome();
  }

  void _goToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: RouteName.layout),
        transitionDuration: SplashScreen.transitionDuration,
        reverseTransitionDuration: SplashScreen.transitionDuration,
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LayoutScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: NovaLogo.heroCurve,
          );
          return FadeTransition(opacity: curved, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showIndicator = !_navigated && !_startedReady;
    final theme = Theme.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<CategoriesCubit, CategoriesState>(
          listener: (_, _) => _tryNavigate(),
        ),
        BlocListener<HomeCubit, HomeState>(listener: (_, _) => _tryNavigate()),
      ],
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Stack(
          alignment: Alignment.center,
          children: [
            const Center(child: NovaLogo(height: NovaLogo.splashHeight)),
            SizedBox(height: 100.h),
            if (showIndicator)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      bottom: SplashScreen.indicatorBottomPadding,
                    ),
                    child: Center(
                      child: SizedBox(
                        width: SplashScreen.indicatorSize,
                        height: SplashScreen.indicatorSize,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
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
