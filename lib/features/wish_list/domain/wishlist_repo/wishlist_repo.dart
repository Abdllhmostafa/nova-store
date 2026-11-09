import 'package:dart_either/dart_either.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';

abstract class WishlistRepo {
  Future<Either<Failure, List<ProductEntity>>> getWishList();
  Future<Either<Failure, List<ProductEntity>>> add(String productId);
  Future<Either<Failure, List<ProductEntity>>> remove(String productId);
}
