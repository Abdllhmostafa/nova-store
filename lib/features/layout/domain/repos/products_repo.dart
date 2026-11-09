import 'package:dart_either/dart_either.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';

abstract class ProductsRepo {
  Future<Either<Failure, List<ProductEntity>>> getAllProducts();
}
