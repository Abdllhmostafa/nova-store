import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/data/data_source/auth_local_data_source.dart';
import 'package:nova_store/features/auth/data/data_source/auth_remote_data_source.dart';
import 'package:nova_store/features/auth/data/repos_imp/auth_repo_imp.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class FakeRegisterRequestEntity extends Fake implements RegisterRequestEntity {}

class FakeUserEntity extends Fake implements UserEntity {}

void main() {
  late MockAuthRemoteDataSource mockRemote;
  late MockAuthLocalDataSource mockLocal;
  late AuthRepoImpl repo;

  setUpAll(() {
    registerFallbackValue(FakeRegisterRequestEntity());
    registerFallbackValue(FakeUserEntity());
  });

  setUp(() {
    mockRemote = MockAuthRemoteDataSource();
    mockLocal = MockAuthLocalDataSource();
    repo = AuthRepoImpl(mockRemote, mockLocal);

    when(() => mockLocal.saveUser(any())).thenAnswer((_) async {});
    when(() => mockLocal.clearUser()).thenAnswer((_) async {});
  });

  const tUser = UserEntity(
    uid: 'uid_1',
    name: 'Abdullah',
    email: 'abdullah@example.com',
    phone: '01000000000',
    role: 'user',
  );

  group('login', () {
    test('saves user locally and returns Right(UserEntity) on success', () async {
      when(
        () => mockRemote.login(
          email: 'abdullah@example.com',
          password: 'Password123!',
        ),
      ).thenAnswer((_) async => tUser);

      final result = await repo.login(
        email: 'abdullah@example.com',
        password: 'Password123!',
      );

      expect(result.isRight, isTrue);
      expect(result.getOrNull(), tUser);
      verify(() => mockLocal.saveUser(tUser)).called(1);
    });

    test('returns Left(Failure) when remote throws', () async {
      when(
        () => mockRemote.login(
          email: 'abdullah@example.com',
          password: 'Password123!',
        ),
      ).thenThrow(Exception('boom'));

      final result = await repo.login(
        email: 'abdullah@example.com',
        password: 'Password123!',
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull(), isA<Failure>());
      verifyNever(() => mockLocal.saveUser(any()));
    });
  });

  group('register', () {
    const request = RegisterRequestEntity(
      name: 'Abdullah',
      email: 'abdullah@example.com',
      password: 'Password123!',
      rePassword: 'Password123!',
      phone: '01000000000',
    );

    test('saves user locally and returns Right(UserEntity) on success', () async {
      when(() => mockRemote.register(request)).thenAnswer((_) async => tUser);

      final result = await repo.register(request);

      expect(result.isRight, isTrue);
      expect(result.getOrNull(), tUser);
      verify(() => mockLocal.saveUser(tUser)).called(1);
    });

    test('returns Left(Failure) when remote throws', () async {
      when(() => mockRemote.register(request)).thenThrow(Exception('failed'));

      final result = await repo.register(request);

      expect(result.isLeft, isTrue);
      verifyNever(() => mockLocal.saveUser(any()));
    });
  });

  group('logout', () {
    test('signs out remotely and clears local user cache', () async {
      when(() => mockRemote.logout()).thenAnswer((_) async {});

      final result = await repo.logout();

      expect(result.isRight, isTrue);
      verifyInOrder([
        () => mockRemote.logout(),
        () => mockLocal.clearUser(),
      ]);
    });
  });
}
