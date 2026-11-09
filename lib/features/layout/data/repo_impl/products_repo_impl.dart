import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/errror_handling.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/data/data_source/product_remote_data_source.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/domain/repos/products_repo.dart';

@LazySingleton(as: ProductsRepo)
class ProductsRepoImpl implements ProductsRepo {
  final ProductRemoteDataSource remoteDataSource;

  ProductsRepoImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<ProductEntity>>> getAllProducts() async {
    try {
      final productsModelList = await remoteDataSource.getAllProducts();
      return Right(productsModelList);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }
}
