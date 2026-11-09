import 'package:nova_store/features/layout/domain/entity/products_entity.dart';

abstract class HomeState {}

class HomeInitialState extends HomeState {}

class HomeLoadingState extends HomeState {}

class HomeSuccessState extends HomeState {
  final List<ProductEntity> products;
  HomeSuccessState({required this.products});
}

class HomeErrorState extends HomeState {
  final String message;
  HomeErrorState({required this.message});
}
