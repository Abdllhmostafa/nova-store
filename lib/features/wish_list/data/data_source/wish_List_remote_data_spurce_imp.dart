import 'package:injectable/injectable.dart';
import 'package:nova_store/core/services/app_service.dart';
import 'package:nova_store/features/layout/data/models/products_model.dart';
import 'package:nova_store/features/wish_list/data/data_source/wish_list_remotr_data_source.dart';

@LazySingleton(as: WishlistRemoteDataSource)
class WishlistRemoteDataSourceImpl implements WishlistRemoteDataSource {
  final AppService _service;
  WishlistRemoteDataSourceImpl(this._service);

  @override
  Future<List<ProductModel>> getWishlist() async =>
      (await _service.getWishlist()).data;

  @override
  Future<void> add(String productId) =>
      _service.addToWishlist({'productId': productId});

  @override
  Future<void> remove(String productId) =>
      _service.removeFromWishlist(productId);
}
