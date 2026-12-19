import 'package:dart_either/dart_either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';
import 'package:nova_store/features/cart/domain/use_case/cart_use_cases.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_state.dart';

@injectable
class CartCubit extends Cubit<CartState> {
  final GetCartUseCase _getCart;
  final AddToCartUseCase _addToCart;
  final UpdateCartItemUseCase _updateItem;
  final RemoveCartItemUseCase _removeItem;
  final ClearCartUseCase _clearCart;

  CartCubit(
    this._getCart,
    this._addToCart,
    this._updateItem,
    this._removeItem,
    this._clearCart,
  ) : super(CartInitialState());

  Future<void> getCart() async {
    emit(CartLoadingState());
    _handle(await _getCart());
  }

  Future<void> addToCart(CartItemEntity item, {int? maxStock}) async => _handle(
    await _addToCart(item, maxStock: maxStock),
    message: 'Added to cart',
  );

  Future<void> updateQuantity(String sku, int count) async {
    if (count < 1) return removeItem(sku);
    _handle(await _updateItem(sku, count));
  }

  Future<void> removeItem(String sku) async =>
      _handle(await _removeItem(sku));

  Future<void> clear() async => _handle(await _clearCart());

  void reset() => emit(CartInitialState());

  void _handle(Either<Failure, CartEntity> result, {String? message}) {
    result.fold(
      ifLeft: (f) => emit(
        f is UnauthorizedFailure
            ? CartUnauthorizedState()
            : CartErrorState(f.message),
      ),
      ifRight: (cart) => emit(CartSuccessState(cart, message: message)),
    );
  }
}
