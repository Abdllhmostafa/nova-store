import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/di/injection.dart';
import 'package:nova_store/core/routes/app_routers.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/features/auth/domain/repos/auth_repo.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';
import 'package:nova_store/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
  late final CartCubit _cartCubit;
  late final WishlistCubit _wishlistCubit;
  StreamSubscription<bool>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _cartCubit = getIt<CartCubit>();
    _wishlistCubit = getIt<WishlistCubit>();

    // Keep cart & wishlist synchronized with Firebase Auth session state.
    _authSubscription = getIt<AuthRepo>().authStateChanges.listen((isSignedIn) {
      if (!isSignedIn) {
        _cartCubit.reset();
        _wishlistCubit.reset();
      } else {
        _wishlistCubit.getWishlist();
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cartCubit.close();
    _wishlistCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<AuthCubit>()),
        BlocProvider(
          create: (context) => getIt<CategoriesCubit>()..getCategories(),
        ),
        BlocProvider(create: (context) => getIt<HomeCubit>()..getProducts()),
        BlocProvider.value(value: _cartCubit),
        BlocProvider.value(value: _wishlistCubit),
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
