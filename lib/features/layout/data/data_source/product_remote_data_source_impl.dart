import 'package:injectable/injectable.dart';
import 'package:nova_store/core/services/app_service.dart';
import 'package:nova_store/features/layout/data/data_source/product_remote_data_source.dart';
import 'package:nova_store/features/layout/data/models/products_model.dart';

@LazySingleton(as: ProductRemoteDataSource)
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final AppService apiService;

  ProductRemoteDataSourceImpl(this.apiService);

  @override
  Future<List<ProductModel>> getAllProducts() async {
    final first = await apiService.getAllproducts(page: 1);
    final products = [...first.data];

    if (first.numberOfPages > 1) {
      final rest = await Future.wait([
        for (var p = 2; p <= first.numberOfPages; p++)
          apiService.getAllproducts(page: p),
      ]);
      for (final res in rest) {
        products.addAll(res.data);
      }
    }
    return products;
  }
}
