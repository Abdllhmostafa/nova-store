import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/di/injection.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/auth/presentation/screens/login_screen.dart';
import 'package:nova_store/features/auth/presentation/screens/register_screen.dart';
import 'package:nova_store/features/cart/presentation/screens/cart_screen.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';
import 'package:nova_store/features/orders/presentation/manager/checkout_cubit.dart';
import 'package:nova_store/features/orders/presentation/manager/orders_cubit.dart';
import 'package:nova_store/features/orders/presentation/screens/checkout_screen.dart';
import 'package:nova_store/features/orders/presentation/screens/order_success_screen.dart';
import 'package:nova_store/features/orders/presentation/screens/orders_screen.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/layout/presentation/screens/layout_screen.dart';
import 'package:nova_store/features/layout/presentation/screens/product_details_screen.dart';
import 'package:nova_store/features/layout/presentation/screens/products_screen.dart';
import 'package:nova_store/features/profile/presentation/manager/profile_cubit.dart';
import 'package:nova_store/features/profile/presentation/screen/edit_profile_screen.dart';
import 'package:nova_store/features/profile/presentation/screen/profile_screen.dart';
import 'package:nova_store/features/search/presentation/manager/search_cubit.dart';
import 'package:nova_store/features/search/presentation/screens/search_screen.dart';
import 'package:nova_store/features/splash/presentation/screens/splash_screen.dart';
import 'package:nova_store/features/wish_list/presentation/screens/wish_list_screen.dart';

class AppRouters {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteName.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case RouteName.login:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => getIt<AuthCubit>(),
            child: const LoginScreen(),
          ),
        );
      case RouteName.register:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => getIt<AuthCubit>(),
            child: const RegisterScreen(),
          ),
        );
      case RouteName.layout:
        return MaterialPageRoute(builder: (_) => const LayoutScreen());
      case RouteName.productsScreen:
        final args = settings.arguments as Map<String, String>;
        return MaterialPageRoute(
          builder: (context) => ProductsScreen(
            title: args['categoryName']!,
            products: context.read<HomeCubit>().productsByCategory(
              args['categoryId']!,
            ),
            onProductTap: (product) => Navigator.pushNamed(
              context,
              RouteName.productDetails,
              arguments: product,
            ),
          ),
        );
      case RouteName.productDetails:
        final product = settings.arguments as ProductEntity;
        return MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(product: product),
        );
      case RouteName.search:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (_) =>
                getIt<SearchCubit>()
                  ..load(context.read<HomeCubit>().allProduct),
            child: const SearchScreen(),
          ),
        );
      case RouteName.cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());
      case RouteName.checkout:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<CheckoutCubit>(),
            child: const CheckoutScreen(),
          ),
        );
      case RouteName.orderSuccess:
        final result = settings.arguments as PlaceOrderResult;
        return MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(result: result),
        );
      case RouteName.orders:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<OrdersCubit>()..getOrders(),
            child: const OrdersScreen(),
          ),
        );
      case RouteName.wishlist:
        return MaterialPageRoute(builder: (_) => const WishlistScreen());
      case RouteName.profile:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<ProfileCubit>()..load()),
              BlocProvider(create: (_) => getIt<AuthCubit>()),
            ],
            child: const ProfileScreen(),
          ),
        );
      case RouteName.updateProfileScreen:
        return MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: context.read<ProfileCubit>(),
            child: const EditProfileScreen(),
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Route Not Found'))),
        );
    }
  }
}
