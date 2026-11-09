import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/errror_handling.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/wish_list/data/data_source/wish_list_remotr_data_source.dart';
import 'package:nova_store/features/wish_list/domain/wishlist_repo/wishlist_repo.dart';

@LazySingleton(as: WishlistRepo)
class WishlistRepoImpl implements WishlistRepo {
  final WishlistRemoteDataSource _remote;
  WishlistRepoImpl(this._remote);

  Future<Either<Failure, List<ProductEntity>>> _fetch() async {
    try {
      return Right(await _remote.getWishlist());
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }

  Future<Either<Failure, List<ProductEntity>>> _mutate(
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
  Future<Either<Failure, List<ProductEntity>>> getWishList() => _fetch();

  @override
  Future<Either<Failure, List<ProductEntity>>> add(String productId) =>
      _mutate(() => _remote.add(productId));

  @override
  Future<Either<Failure, List<ProductEntity>>> remove(String productId) =>
      _mutate(() => _remote.remove(productId));
}
