import 'package:nova_store/features/layout/data/models/products_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getAllProducts();

  Future<List<ProductModel>> getProductsByIds(List<String> ids);
}
