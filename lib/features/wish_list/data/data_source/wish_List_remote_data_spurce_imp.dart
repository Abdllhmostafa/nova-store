import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/data/data_source/product_remote_data_source.dart';
import 'package:nova_store/features/layout/data/models/products_model.dart';
import 'package:nova_store/features/wish_list/data/data_source/wish_list_remotr_data_source.dart';

@LazySingleton(as: WishlistRemoteDataSource)
class WishlistRemoteDataSourceImpl implements WishlistRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final ProductRemoteDataSource _products;

  WishlistRemoteDataSourceImpl(this._auth, this._firestore, this._products);

  CollectionReference<Map<String, dynamic>> _wishlistRef() {
    final user = _auth.currentUser;
    if (user == null) throw UnauthorizedFailure();
    return _firestore.collection('users').doc(user.uid).collection('wishlist');
  }

  @override
  Future<List<ProductModel>> getWishlist() async {
    final snapshot = await _wishlistRef()
        .orderBy('addedAt', descending: true)
        .get();
    final ids = snapshot.docs.map((doc) => doc.id).toList();
    if (ids.isEmpty) return const [];

    final products = await _products.getProductsByIds(ids);
    final byId = {for (final p in products) p.id: p};
    return [for (final id in ids) ?byId[id]];
  }

  @override
  Future<void> add(String productId) => _wishlistRef().doc(productId).set({
    'productId': productId,
    'addedAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> remove(String productId) => _wishlistRef().doc(productId).delete();
}
