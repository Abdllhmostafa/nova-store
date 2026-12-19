import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/core/services/app_service.dart';
import 'package:nova_store/features/auth/data/data_source/auth_local_data_source.dart';
import 'package:nova_store/features/auth/data/models/login_models/login_request_model.dart';
import 'package:nova_store/features/auth/data/models/login_models/login_response_model.dart';
import 'package:nova_store/features/auth/data/models/register_model/register_request_model.dart';
import 'package:nova_store/features/auth/data/models/register_model/register_response_model.dart';
import 'package:nova_store/features/auth/data/repos_imp/auth_repo_imp.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';

class MockAppService extends Mock implements AppService {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class FakeLoginRequestModel extends Fake implements LoginRequestModel {}

class FakeRegisterRequestModel extends Fake implements RegisterRequestModel {}

class FakeUserEntity extends Fake implements UserEntity {}

void main() {
  late MockAppService mockApiService;
  late MockAuthLocalDataSource mockLocalDataSource;
  late AuthRepoImpl repo;

  setUpAll(() {
    registerFallbackValue(FakeLoginRequestModel());
    registerFallbackValue(FakeRegisterRequestModel());
    registerFallbackValue(FakeUserEntity());
  });

  setUp(() {
    mockApiService = MockAppService();
    mockLocalDataSource = MockAuthLocalDataSource();
    repo = AuthRepoImpl(mockApiService, mockLocalDataSource);

    when(() => mockLocalDataSource.saveToken(any())).thenAnswer((_) async {});
    when(() => mockLocalDataSource.saveUser(any())).thenAnswer((_) async {});
  });

  group('login', () {
    const email = 'abdullah@example.com';
    const password = 'Password123!';
    const token = 'sample_jwt_token';

    test(
      'saves token and user and returns Right(UserEntity) when login succeeds with token',
      () async {
        final fakeResponse = LoginResponseModel(
          token: token,
          user: null, // لو عندك UserModel، مرّره هنا لاختبار name و role
        );

        when(
          () => mockApiService.login(any()),
        ).thenAnswer((_) async => fakeResponse);

        final result = await repo.login(email: email, password: password);

        expect(result.isRight, isTrue);
        result.fold(
          ifLeft: (_) => fail('Expected Right(UserEntity), got Left'),
          ifRight: (user) {
            expect(user.email, email);
            expect(user.password, '');
          },
        );

        verify(() => mockApiService.login(any())).called(1);
        verify(() => mockLocalDataSource.saveToken(token)).called(1);
        verify(() => mockLocalDataSource.saveUser(any())).called(1);
      },
    );

    test(
      'returns Left(ServerFailure) and does not save token/user when token is null or empty',
      () async {
        final fakeResponse = LoginResponseModel(token: '');

        when(
          () => mockApiService.login(any()),
        ).thenAnswer((_) async => fakeResponse);

        final result = await repo.login(email: email, password: password);

        expect(result.isLeft, isTrue);
        result.fold(
          ifLeft: (failure) {
            expect(failure, isA<ServerFailure>());
            expect(failure.message, 'Login failed, please try again');
          },
          ifRight: (_) => fail('Expected Left(ServerFailure), got Right'),
        );

        verify(() => mockApiService.login(any())).called(1);
        verifyNever(() => mockLocalDataSource.saveToken(any()));
        verifyNever(() => mockLocalDataSource.saveUser(any()));
      },
    );

    test(
      'returns Left(Failure) handled by ErrorHandler when api throws an exception',
      () async {
        when(
          () => mockApiService.login(any()),
        ).thenThrow(Exception('Network error'));

        final result = await repo.login(email: email, password: password);

        expect(result.isLeft, isTrue);
        result.fold(
          ifLeft: (failure) => expect(failure, isA<Failure>()),
          ifRight: (_) => fail('Expected Left(Failure), got Right'),
        );

        verifyNever(() => mockLocalDataSource.saveToken(any()));
        verifyNever(() => mockLocalDataSource.saveUser(any()));
      },
    );
  });

  group('register', () {
    final registerEntity = RegisterRequestEntity(
      name: 'Abdullah',
      email: 'abdullah@example.com',
      password: 'Password123!',
      rePassword: 'Password123!',
      phone: 01000000000,
    );

    test(
      'saves token (when present) and user and returns Right(UserEntity) on success',
      () async {
        final fakeResponse = RegisterResponseModel(token: 'register_token_123');

        when(
          () => mockApiService.register(any()),
        ).thenAnswer((_) async => fakeResponse);

        final result = await repo.register(registerEntity);

        expect(result.isRight, isTrue);
        result.fold(
          ifLeft: (_) => fail('Expected Right(UserEntity), got Left'),
          ifRight: (user) {
            expect(user.name, 'Abdullah');
            expect(user.email, 'abdullah@example.com');
            expect(user.password, '');
          },
        );

        verify(() => mockApiService.register(any())).called(1);
        verify(
          () => mockLocalDataSource.saveToken('register_token_123'),
        ).called(1);
        verify(() => mockLocalDataSource.saveUser(any())).called(1);
      },
    );

    test(
      'does not call saveToken when token is null, still saves user and returns Right',
      () async {
        final fakeResponse = RegisterResponseModel(token: null);

        when(
          () => mockApiService.register(any()),
        ).thenAnswer((_) async => fakeResponse);

        final result = await repo.register(registerEntity);

        expect(result.isRight, isTrue);
        verifyNever(() => mockLocalDataSource.saveToken(any()));
        verify(() => mockLocalDataSource.saveUser(any())).called(1);
      },
    );

    test('returns Left(Failure) when register throws an exception', () async {
      when(
        () => mockApiService.register(any()),
      ).thenThrow(Exception('Registration failed'));

      final result = await repo.register(registerEntity);

      expect(result.isLeft, isTrue);
      verifyNever(() => mockLocalDataSource.saveToken(any()));
      verifyNever(() => mockLocalDataSource.saveUser(any()));
    });
  });
}
