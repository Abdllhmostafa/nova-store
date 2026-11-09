import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/wish_list/domain/wishlist_repo/wishlist_repo.dart';

@injectable
class GetWishlistUseCase {
  final WishlistRepo _repo;

  GetWishlistUseCase(this._repo);
  Future<Either<Failure, List<ProductEntity>>> call() => _repo.getWishList();
}

@injectable
class AddToWishlistUseCase {
  final WishlistRepo _repo;
  AddToWishlistUseCase(this._repo);
  Future<Either<Failure, List<ProductEntity>>> call(String id) => _repo.add(id);
}

@injectable
class RemoveFromWishlistUseCase {
  final WishlistRepo _repo;
  RemoveFromWishlistUseCase(this._repo);
  Future<Either<Failure, List<ProductEntity>>> call(String id) =>
      _repo.remove(id);
}
