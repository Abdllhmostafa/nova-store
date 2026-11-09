import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/errror_handling.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/data/data_source/cart_remote_data_source.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';
import 'package:nova_store/features/cart/domain/repo/cart_repo.dart';

@LazySingleton(as: CartRepo)
class CartRepoImpl implements CartRepo {
  final CartRemoteDataSource _remote;
  CartRepoImpl(this._remote);

  Future<Either<Failure, CartEntity>> _fetch() async {
    try {
      return Right(await _remote.getCart());
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }

  // بننفذ التعديل وبعدين نجيب السلة من السيرفر، فالـ UI دايماً شايف الحالة الحقيقية
  Future<Either<Failure, CartEntity>> _mutate(
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
    return _fetch();
  }

  @override
  Future<Either<Failure, CartEntity>> getCart() => _fetch();

  @override
  Future<Either<Failure, CartEntity>> addToCart(String productId) =>
      _mutate(() => _remote.addToCart(productId));

  @override
  Future<Either<Failure, CartEntity>> updateQuantity(
    String productId,
    int count,
  ) => _mutate(() => _remote.updateQuantity(productId, count));

  @override
  Future<Either<Failure, CartEntity>> removeItem(String productId) =>
      _mutate(() => _remote.removeItem(productId));

  @override
  Future<Either<Failure, CartEntity>> clearCart() =>
      _mutate(() => _remote.clearCart());
}
