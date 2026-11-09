import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';

abstract class CartState {}

class CartInitialState extends CartState {}

class CartLoadingState extends CartState {}

class CartSuccessState extends CartState {
  final CartEntity cart;
  final String? message; // بتتملي في الإضافة بس عشان الـ SnackBar
  CartSuccessState(this.cart, {this.message});
}

class CartErrorState extends CartState {
  final String message;
  CartErrorState(this.message);
}

class CartUnauthorizedState extends CartState {}
