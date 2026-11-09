import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/domain/entity/categories_entity.dart';
import 'package:nova_store/features/layout/domain/repos/category_repo.dart';

@injectable
class CategoriesUseCase {
  final CategoryRepo repo;

  CategoriesUseCase(this.repo);

  Future<Either<Failure, List<CategoryEntity>>> call() async {
    return await repo.getCategories();
  }
}
