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
  Future<Either<Failure, CartEntity>> addToCart(
    CartItemEntity item, {
    int? maxStock,
  }) => _mutate(() => _remote.addToCart(item, maxStock: maxStock));

  @override
  Future<Either<Failure, CartEntity>> updateQuantity(String sku, int count) =>
      _mutate(() => _remote.updateQuantity(sku, count));

  @override
  Future<Either<Failure, CartEntity>> removeItem(String sku) =>
      _mutate(() => _remote.removeItem(sku));

  @override
  Future<Either<Failure, CartEntity>> clearCart() =>
      _mutate(() => _remote.clearCart());
}
