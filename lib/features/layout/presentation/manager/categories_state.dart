import 'package:nova_store/features/layout/domain/entity/categories_entity.dart';

abstract class CategoriesState {}

class CategoriesInitialState extends CategoriesState {}

class CategoriesLoadingState extends CategoriesState {}

class CategoriesSuccessState extends CategoriesState {
  final List<CategoryEntity> categories;
  CategoriesSuccessState(this.categories);
}

class CategoriesErrorState extends CategoriesState {
  final String message;
  CategoriesErrorState(this.message);
}
