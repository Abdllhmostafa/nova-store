import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/di/injection.dart';
import 'package:nova_store/core/network/session_expiry_notifier.dart';
import 'package:nova_store/core/routes/app_routers.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AppRouters _appRouters = AppRouters();
  StreamSubscription<void>? _sessionExpiredSubscription;

  @override
  void initState() {
    super.initState();
    _sessionExpiredSubscription = getIt<SessionExpiryNotifier>()
        .onSessionExpired
        .listen((_) {
          _handleSessionExpired();
        });
  }

  void _handleSessionExpired() {
    final navigator = AppRouters.navigatorKey.currentState;
    final context = AppRouters.navigatorKey.currentContext;
    if (navigator == null) return;

    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Session expired. Please sign in again — your cart is saved.',
          ),
        ),
      );
    }

    navigator.pushNamedAndRemoveUntil(RouteName.login, (route) => false);
  }

  @override
  void dispose() {
    _sessionExpiredSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<AuthCubit>()),
        BlocProvider(create: (context) => getIt<CategoriesCubit>()),
        BlocProvider(create: (context) => getIt<HomeCubit>()..getProducts()),
        BlocProvider(create: (context) => getIt<CartCubit>()),
        BlocProvider(
          create: (context) => getIt<WishlistCubit>()..getWishlist(),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            navigatorKey: AppRouters.navigatorKey,
            theme: ThemeData(
              scaffoldBackgroundColor: const Color(0xffc6c7c7),
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                elevation: 0,
                centerTitle: true,
                titleTextStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            debugShowCheckedModeBanner: false,
            initialRoute: RouteName.layout,
            onGenerateRoute: _appRouters.generateRoute,
          );
        },
      ),
    );
  }
}
