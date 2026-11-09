import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/domain/repos/products_repo.dart';

@injectable
class GetProductsUseCase {
  final ProductsRepo repo;

  GetProductsUseCase(this.repo);

  Future<Either<Failure, List<ProductEntity>>> call() async {
    return await repo.getAllProducts();
  }
}
