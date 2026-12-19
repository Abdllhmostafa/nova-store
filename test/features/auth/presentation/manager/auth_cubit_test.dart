import 'package:dart_either/dart_either.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/di/injection.dart' as di;
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/core/network/session_expiry_notifier.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/auth/domain/usecase/login_use_case.dart';
import 'package:nova_store/features/auth/domain/usecase/register_use_case.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_state.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class MockSessionExpiryNotifier extends Mock implements SessionExpiryNotifier {}

class MockCartCubit extends Mock implements CartCubit {}

class MockWishlistCubit extends Mock implements WishlistCubit {}

class FakeRegisterRequestEntity extends Fake implements RegisterRequestEntity {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthCubit authCubit;
  late MockLoginUseCase mockLoginUseCase;
  late MockRegisterUseCase mockRegisterUseCase;
  late MockSessionExpiryNotifier mockSessionExpiryNotifier;
  late MockCartCubit mockCartCubit;
  late MockWishlistCubit mockWishlistCubit;

  final storage = <String, String>{};
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  void registerMocksInGetIt(GetIt sl) {
    sl.allowReassignment = true;
    sl.registerSingleton<SessionExpiryNotifier>(mockSessionExpiryNotifier);
    sl.registerSingleton<CartCubit>(mockCartCubit);
    sl.registerSingleton<WishlistCubit>(mockWishlistCubit);
  }

  setUpAll(() {
    registerFallbackValue(FakeRegisterRequestEntity());

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (
          MethodCall call,
        ) async {
          switch (call.method) {
            case 'write':
              final key = call.arguments['key'] as String?;
              final value = call.arguments['value'] as String?;
              if (key != null && value != null) {
                storage[key] = value;
              }
              return null;
            case 'read':
              final key = call.arguments['key'] as String?;
              return key != null ? storage[key] : null;
            case 'delete':
              final key = call.arguments['key'] as String?;
              if (key != null) storage.remove(key);
              return null;
            case 'deleteAll':
              storage.clear();
              return null;
            default:
              return null;
          }
        });
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  setUp(() async {
    storage.clear();
    await GetIt.instance.reset();
    await di.getIt.reset();

    mockLoginUseCase = MockLoginUseCase();
    mockRegisterUseCase = MockRegisterUseCase();
    mockSessionExpiryNotifier = MockSessionExpiryNotifier();
    mockCartCubit = MockCartCubit();
    mockWishlistCubit = MockWishlistCubit();

    registerMocksInGetIt(GetIt.instance);
    registerMocksInGetIt(di.getIt);

    authCubit = AuthCubit(mockLoginUseCase, mockRegisterUseCase);
  });

  tearDown(() async {
    await authCubit.close();
    await GetIt.instance.reset();
    await di.getIt.reset();
  });

  group('AuthCubit', () {
    const tEmail = 'abdullah@test.com';
    const tPassword = 'password123';
    final tUser = UserEntity(
      name: 'Abdullah',
      email: tEmail,
      password: '',
      role: 'user',
    );

    test(
      'login emits [LoadingState, SuccessState] and resets SessionExpiryNotifier on success',
      () async {
        when(
          () => mockLoginUseCase.call(email: tEmail, password: tPassword),
        ).thenAnswer((_) async => Right(tUser));

        final states = <AuthState>[];
        final sub = authCubit.stream.listen(states.add);

        await authCubit.login(tEmail, tPassword);
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<LoadingState>(),
          isA<SuccessState>().having((s) => s.message, 'message', tEmail),
        ]);
        verify(() => mockSessionExpiryNotifier.reset()).called(1);
        expect(storage['isLoggedIn'], 'true');

        await sub.cancel();
      },
    );

    test('login emits [LoadingState, ErrorState] on failure', () async {
      when(
        () => mockLoginUseCase.call(email: tEmail, password: tPassword),
      ).thenAnswer((_) async => Left(ServerFailure('Invalid credentials')));

      final states = <AuthState>[];
      final sub = authCubit.stream.listen(states.add);

      await authCubit.login(tEmail, tPassword);
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        isA<LoadingState>(),
        isA<ErrorState>().having(
          (s) => s.errorMessage,
          'errorMessage',
          'Invalid credentials',
        ),
      ]);
      verifyNever(() => mockSessionExpiryNotifier.reset());

      await sub.cancel();
    });

    test(
      'register emits [LoadingState, SuccessState] with please login message and resets SessionExpiryNotifier',
      () async {
        final request = RegisterRequestEntity(
          name: 'Abdullah',
          email: tEmail,
          password: tPassword,
          rePassword: tPassword,
          phone: 01000000000,
        );

        when(
          () => mockRegisterUseCase.call(any()),
        ).thenAnswer((_) async => Right(tUser));

        final states = <AuthState>[];
        final sub = authCubit.stream.listen(states.add);

        await authCubit.register(request);
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<LoadingState>(),
          isA<SuccessState>().having(
            (s) => s.message,
            'message',
            contains('please login'),
          ),
        ]);
        verify(() => mockSessionExpiryNotifier.reset()).called(1);
        expect(storage['isLoggedIn'], isNull);

        await sub.cancel();
      },
    );

    test(
      'logout resets SessionExpiryNotifier, CartCubit, WishlistCubit and emits InitialState',
      () async {
        storage['isLoggedIn'] = 'true';

        final states = <AuthState>[];
        final sub = authCubit.stream.listen(states.add);

        await authCubit.logout();
        await Future<void>.delayed(Duration.zero);

        verify(() => mockSessionExpiryNotifier.reset()).called(1);
        verify(() => mockCartCubit.reset()).called(1);
        verify(() => mockWishlistCubit.reset()).called(1);
        expect(authCubit.state, isA<InitialState>());
        expect(storage, isEmpty);

        await sub.cancel();
      },
    );
  });
}
