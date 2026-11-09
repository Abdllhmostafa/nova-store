import 'package:nova_store/features/layout/data/models/products_model.dart';

abstract class WishlistRemoteDataSource {
  Future<List<ProductModel>> getWishlist();
  Future<void> add(String productId);
  Future<void> remove(String productId);
}
