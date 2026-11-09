import 'package:nova_store/features/layout/domain/entity/products_entity.dart';

abstract class SearchState {}

class SearchInitialState extends SearchState {}

class SearchEmptyState extends SearchState {
  final String query;
  SearchEmptyState(this.query);
}

class SearchSuccessState extends SearchState {
  final List<ProductEntity> products;
  SearchSuccessState(this.products);
}
