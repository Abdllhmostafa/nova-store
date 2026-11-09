import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/errror_handling.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/core/services/app_service.dart';
import 'package:nova_store/features/auth/data/data_source/auth_local_data_source.dart';
import 'package:nova_store/features/auth/data/models/login_models/login_request_model.dart';
import 'package:nova_store/features/auth/data/models/register_model/register_request_model.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/auth/domain/repos/auth_repo.dart';

@LazySingleton(as: AuthRepo)
class AuthRepoImpl implements AuthRepo {
  final AuthLocalDataSource _local;
  final AppService _authApiService;

  AuthRepoImpl(this._authApiService, this._local);

  @override
  Future<Either<Failure, UserEntity>> login({
    required String? email,
    required String? password,
  }) async {
    try {
      final request = LoginRequestModel(email: email!, password: password!);
      final response = await _authApiService.login(request);

      final token = response.token;
      if (token == null || token.isEmpty) {
        return Left(ServerFailure('Login failed, please try again'));
      }
      await _local.saveToken(token);

      final userEntity = UserEntity(
        name: response.user?.name ?? '',
        email: response.user?.email ?? email,
        password: '',
        role: response.user?.role ?? '',
      );
      await _local.saveUser(userEntity);
      return Right(userEntity);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register(
    RegisterRequestEntity registerRequest,
  ) async {
    try {
      final requestModel = RegisterRequestModel(
        name: registerRequest.name,
        email: registerRequest.email,
        password: registerRequest.password,
        rePassword: registerRequest.rePassword,
        phone: registerRequest.phone.toString(),
      );

      final response = await _authApiService.register(requestModel);

      final userEntity = UserEntity(
        name: registerRequest.name,
        email: response.user?.email ?? registerRequest.email,
        phone: registerRequest.phone.toString(),
        password: '',
        role: response.user?.role ?? '',
      );

      if (response.token != null && response.token!.isNotEmpty) {
        await _local.saveToken(response.token!);
      }
      await _local.saveUser(userEntity);

      return Right(userEntity);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }
}
