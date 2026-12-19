import 'package:dart_either/dart_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/auth/domain/usecase/login_use_case.dart';
import 'package:nova_store/features/auth/domain/usecase/logout_use_case.dart';
import 'package:nova_store/features/auth/domain/usecase/register_use_case.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_state.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

class MockForgotPasswordUseCase extends Mock implements ForgotPasswordUseCase {}

class FakeRegisterRequestEntity extends Fake implements RegisterRequestEntity {}

void main() {
  late AuthCubit authCubit;
  late MockLoginUseCase mockLoginUseCase;
  late MockRegisterUseCase mockRegisterUseCase;
  late MockLogoutUseCase mockLogoutUseCase;
  late MockForgotPasswordUseCase mockForgotPasswordUseCase;

  setUpAll(() {
    registerFallbackValue(FakeRegisterRequestEntity());
  });

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockRegisterUseCase = MockRegisterUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    mockForgotPasswordUseCase = MockForgotPasswordUseCase();

    authCubit = AuthCubit(
      mockLoginUseCase,
      mockRegisterUseCase,
      mockLogoutUseCase,
      mockForgotPasswordUseCase,
    );
  });

  tearDown(() async {
    await authCubit.close();
  });

  group('AuthCubit', () {
    const tEmail = 'abdullah@test.com';
    const tPassword = 'password123';
    const tUser = UserEntity(
      uid: 'uid_1',
      name: 'Abdullah',
      email: tEmail,
      phone: '01000000000',
      role: 'user',
    );

    test('login emits [LoadingState, SuccessState] on success', () async {
      when(
        () => mockLoginUseCase.call(email: tEmail, password: tPassword),
      ).thenAnswer((_) async => const Right(tUser));

      final states = <AuthState>[];
      final sub = authCubit.stream.listen(states.add);

      await authCubit.login(tEmail, tPassword);
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        isA<LoadingState>(),
        isA<SuccessState>().having(
          (s) => s.message,
          'message',
          contains('Abdullah'),
        ),
      ]);

      await sub.cancel();
    });

    test('login emits [LoadingState, ErrorState] on failure', () async {
      when(
        () => mockLoginUseCase.call(email: tEmail, password: tPassword),
      ).thenAnswer((_) async => Left(ServerFailure('Invalid email or password')));

      final states = <AuthState>[];
      final sub = authCubit.stream.listen(states.add);

      await authCubit.login(tEmail, tPassword);
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        isA<LoadingState>(),
        isA<ErrorState>().having(
          (s) => s.errorMessage,
          'errorMessage',
          'Invalid email or password',
        ),
      ]);

      await sub.cancel();
    });

    test('register emits [LoadingState, SuccessState] on success', () async {
      const request = RegisterRequestEntity(
        name: 'Abdullah',
        email: tEmail,
        password: tPassword,
        rePassword: tPassword,
        phone: '01000000000',
      );

      when(
        () => mockRegisterUseCase.call(any()),
      ).thenAnswer((_) async => const Right(tUser));

      final states = <AuthState>[];
      final sub = authCubit.stream.listen(states.add);

      await authCubit.register(request);
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        isA<LoadingState>(),
        isA<SuccessState>().having(
          (s) => s.message,
          'message',
          contains('Welcome'),
        ),
      ]);

      await sub.cancel();
    });

    test(
      'sendPasswordReset emits [LoadingState, PasswordResetSentState] on success',
      () async {
        when(
          () => mockForgotPasswordUseCase.call(tEmail),
        ).thenAnswer((_) async => const Right(null));

        final states = <AuthState>[];
        final sub = authCubit.stream.listen(states.add);

        await authCubit.sendPasswordReset(' $tEmail ');
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<LoadingState>(),
          isA<PasswordResetSentState>().having(
            (s) => s.message,
            'message',
            contains(tEmail),
          ),
        ]);

        await sub.cancel();
      },
    );

    test('logout calls LogoutUseCase and emits InitialState', () async {
      when(
        () => mockLogoutUseCase.call(),
      ).thenAnswer((_) async => const Right(null));

      final states = <AuthState>[];
      final sub = authCubit.stream.listen(states.add);

      await authCubit.logout();
      await Future<void>.delayed(Duration.zero);

      verify(() => mockLogoutUseCase.call()).called(1);
      expect(states, [isA<InitialState>()]);

      await sub.cancel();
    });
  });
}
