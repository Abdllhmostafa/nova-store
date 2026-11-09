import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/di/injection.dart';
import 'package:nova_store/core/routes/app_routers.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/features/auth/presentation/manager/Auth_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouters = AppRouters();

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
            onGenerateRoute: appRouters.generateRoute,
          );
        },
      ),
    );
  }
}
