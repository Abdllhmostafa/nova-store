import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';
import 'package:nova_store/features/cart/domain/repo/cart_repo.dart';

@injectable
class GetCartUseCase {
  final CartRepo _repo;
  GetCartUseCase(this._repo);
  Future<Either<Failure, CartEntity>> call() => _repo.getCart();
}

@injectable
class AddToCartUseCase {
  final CartRepo _repo;
  AddToCartUseCase(this._repo);
  Future<Either<Failure, CartEntity>> call(
    CartItemEntity item, {
    int? maxStock,
  }) => _repo.addToCart(item, maxStock: maxStock);
}

@injectable
class UpdateCartItemUseCase {
  final CartRepo _repo;
  UpdateCartItemUseCase(this._repo);
  Future<Either<Failure, CartEntity>> call(String sku, int count) =>
      _repo.updateQuantity(sku, count);
}

@injectable
class RemoveCartItemUseCase {
  final CartRepo _repo;
  RemoveCartItemUseCase(this._repo);
  Future<Either<Failure, CartEntity>> call(String sku) =>
      _repo.removeItem(sku);
}

@injectable
class ClearCartUseCase {
  final CartRepo _repo;
  ClearCartUseCase(this._repo);
  Future<Either<Failure, CartEntity>> call() => _repo.clearCart();
}
