import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/features/layout/data/data_source/product_remote_data_source.dart';
import 'package:nova_store/features/layout/data/models/products_model.dart';

@LazySingleton(as: ProductRemoteDataSource)
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final FirebaseFirestore _firestore;

  ProductRemoteDataSourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection('products');

  @override
  Future<List<ProductModel>> getAllProducts() async {
    final snapshot = await _products.orderBy('order').get();

    return snapshot.docs
        .map(ProductModel.fromFirestore)
        .where((product) => product.isActive)
        .toList();
  }

  @override
  Future<List<ProductModel>> getProductsByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];

    // Firestore limits `whereIn` queries to 30 items per request.
    final results = <ProductModel>[];
    for (var i = 0; i < ids.length; i += 30) {
      final chunk = ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30);
      final snapshot = await _products
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      results.addAll(snapshot.docs.map(ProductModel.fromFirestore));
    }
    return results;
  }
}
