import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/errror_handling.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/data/data_source/category_remote_data_source.dart';
import 'package:nova_store/features/layout/domain/entity/categories_entity.dart';
import 'package:nova_store/features/layout/domain/repos/category_repo.dart';

@LazySingleton(as: CategoryRepo)
class CategoryRepoImpl implements CategoryRepo {
  final CategoryRemoteDataSource _categoryRemoteDataSource;

  CategoryRepoImpl({required this._categoryRemoteDataSource});

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    try {
      final models = await _categoryRemoteDataSource.getCategory();

      List<CategoryEntity> categories = models;
      return Right(categories);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }
}
