import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/widgets/nova_logo.dart';
import 'package:nova_store/features/auth/domain/repos/auth_repo.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_state.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_state.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_state.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/home_state.dart';
import 'package:nova_store/features/layout/presentation/screens/layout_screen.dart';
import 'package:nova_store/features/splash/presentation/screens/splash_screen.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_state.dart';
import 'package:nova_store/main.dart';

class MockAuthRepo extends Mock implements AuthRepo {}

class MockAuthCubit extends Mock implements AuthCubit {}

class MockCategoriesCubit extends Mock implements CategoriesCubit {}

class MockHomeCubit extends Mock implements HomeCubit {}

class MockCartCubit extends Mock implements CartCubit {}

class MockWishlistCubit extends Mock implements WishlistCubit {}

void main() {
  final getIt = GetIt.instance;

  late MockAuthRepo authRepo;
  late MockAuthCubit authCubit;
  late MockCategoriesCubit categoriesCubit;
  late MockHomeCubit homeCubit;
  late MockCartCubit cartCubit;
  late MockWishlistCubit wishlistCubit;

  setUp(() async {
    await getIt.reset();

    authRepo = MockAuthRepo();
    authCubit = MockAuthCubit();
    categoriesCubit = MockCategoriesCubit();
    homeCubit = MockHomeCubit();
    cartCubit = MockCartCubit();
    wishlistCubit = MockWishlistCubit();

    when(() => authRepo.isLoggedIn).thenReturn(false);
    when(() => authRepo.authStateChanges).thenAnswer((_) => const Stream.empty());

    when(() => authCubit.state).thenReturn(InitialState());
    when(() => authCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => authCubit.close()).thenAnswer((_) async {});

    when(() => categoriesCubit.state).thenReturn(CategoriesInitialState());
    when(() => categoriesCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => categoriesCubit.getCategories()).thenReturn(null);
    when(() => categoriesCubit.close()).thenAnswer((_) async {});

    when(() => homeCubit.state).thenReturn(HomeInitialState());
    when(() => homeCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => homeCubit.getProducts()).thenAnswer((_) async {});
    when(() => homeCubit.close()).thenAnswer((_) async {});

    when(() => cartCubit.state).thenReturn(CartInitialState());
    when(() => cartCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cartCubit.reset()).thenReturn(null);
    when(() => cartCubit.close()).thenAnswer((_) async {});

    when(() => wishlistCubit.state).thenReturn(WishlistInitialState());
    when(() => wishlistCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => wishlistCubit.reset()).thenReturn(null);
    when(() => wishlistCubit.close()).thenAnswer((_) async {});

    getIt.registerSingleton<AuthRepo>(authRepo);
    getIt.registerSingleton<AuthCubit>(authCubit);
    getIt.registerSingleton<CategoriesCubit>(categoriesCubit);
    getIt.registerSingleton<HomeCubit>(homeCubit);
    getIt.registerSingleton<CartCubit>(cartCubit);
    getIt.registerSingleton<WishlistCubit>(wishlistCubit);
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'Splash shows indicator while loading (even past 6s), hides on transition, and flies nova_logo Hero over 1200ms',
    (WidgetTester tester) async {
      final categoriesController =
          StreamController<CategoriesState>.broadcast();
      final homeController = StreamController<HomeState>.broadcast();
      addTearDown(categoriesController.close);
      addTearDown(homeController.close);

      when(() => categoriesCubit.state).thenReturn(CategoriesLoadingState());
      when(
        () => categoriesCubit.stream,
      ).thenAnswer((_) => categoriesController.stream);
      when(() => homeCubit.state).thenReturn(HomeLoadingState());
      when(() => homeCubit.stream).thenAnswer((_) => homeController.stream);

      await tester.pumpWidget(const MyApp());
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(LayoutScreen), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final screenSize = tester.getSize(find.byType(SplashScreen));
      final logoCenter = tester.getCenter(find.byType(NovaLogo));
      final indicatorCenter = tester.getCenter(
        find.byType(CircularProgressIndicator),
      );
      expect(logoCenter.dx, closeTo(screenSize.width / 2, 0.5));
      expect(logoCenter.dy, closeTo(screenSize.height / 2, 0.5));
      expect(indicatorCenter.dx, closeTo(screenSize.width / 2, 0.5));
      expect(indicatorCenter.dy, greaterThan(screenSize.height * 0.75));

      final splashHero = tester.widget<Hero>(find.byType(Hero));
      expect(splashHero.tag, NovaLogo.heroTag);
      expect(splashHero.curve, Curves.easeInOutCubic);
      expect(
        tester.widget<NovaLogo>(find.byType(NovaLogo)).height,
        NovaLogo.splashHeight,
      );

      // Still loading past 6s: no timeout, no error state, spinner keeps running.
      await tester.pump(const Duration(seconds: 7));
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(LayoutScreen), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Data finishes loading -> indicator disappears immediately as transition starts.
      when(
        () => categoriesCubit.state,
      ).thenReturn(CategoriesSuccessState(const []));
      when(() => homeCubit.state).thenReturn(HomeSuccessState(products: []));
      categoriesController.add(CategoriesSuccessState(const []));
      homeController.add(HomeSuccessState(products: []));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump();
      expect(find.byType(LayoutScreen), findsOneWidget);

      // Complete the 1200ms Hero transition.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pump();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(LayoutScreen), findsOneWidget);

      final homeHero = tester.widget<Hero>(find.byType(Hero));
      expect(homeHero.tag, NovaLogo.heroTag);
      expect(
        tester.widget<NovaLogo>(find.byType(NovaLogo)).height,
        NovaLogo.headerHeight,
      );
    },
  );

  testWidgets(
    'Splash does not show indicator if already ready, holds 600ms, then flies nova_logo Hero',
    (WidgetTester tester) async {
      when(
        () => categoriesCubit.state,
      ).thenReturn(CategoriesSuccessState(const []));
      when(() => homeCubit.state).thenReturn(HomeSuccessState(products: []));

      await tester.pumpWidget(const MyApp());
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Still holding stationary before 600ms.
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(LayoutScreen), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Transition starts at 600ms and completes after 1200ms (1800ms total).
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(LayoutScreen), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.pump(const Duration(milliseconds: 650));
      await tester.pump();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(LayoutScreen), findsOneWidget);
    },
  );
}
