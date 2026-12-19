import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/features/auth/domain/repos/auth_repo.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_state.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_state.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_state.dart';
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart';
import 'package:nova_store/features/layout/presentation/manager/home_state.dart';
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

  testWidgets('Splash flies nova_wordmark Hero into LayoutScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Hero), findsOneWidget);

    // Advance past splash delay (1400ms) into the 600ms Hero flight.
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pump(const Duration(milliseconds: 300));

    // Advance to the end of the transition (600ms total).
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(find.byType(Hero), findsOneWidget);
  });
}
