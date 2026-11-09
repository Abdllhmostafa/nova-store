import 'package:nova_store/features/layout/domain/entity/products_entity.dart';

abstract class WishlistState {}

class WishlistInitialState extends WishlistState {}

class WishlistLoadingState extends WishlistState {}

class WishlistSuccessState extends WishlistState {
  final List<ProductEntity> products;
  final Set<String> ids;
  WishlistSuccessState(this.products) : ids = products.map((p) => p.id).toSet();
}

class WishlistErrorState extends WishlistState {
  final String message;
  WishlistErrorState(this.message);
}

class WishlistUnauthorizedState extends WishlistState {}
