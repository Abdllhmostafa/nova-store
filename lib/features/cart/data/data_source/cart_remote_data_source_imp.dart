import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/data/data_source/cart_remote_data_source.dart';
import 'package:nova_store/features/cart/data/models/cart_model.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';

@LazySingleton(as: CartRemoteDataSource)
class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CartRemoteDataSourceImpl(this._auth, this._firestore);

  CollectionReference<Map<String, dynamic>> _cartRef() {
    final user = _auth.currentUser;
    if (user == null) throw UnauthorizedFailure();
    return _firestore.collection('users').doc(user.uid).collection('cart');
  }

  @override
  Future<CartModel> getCart() async {
    final snapshot = await _cartRef().get();
    final items = snapshot.docs
        .map((doc) => CartItemModel.fromMap(doc.id, doc.data()))
        .toList();
    return CartModel.fromItems(items);
  }

  @override
  Future<void> addToCart(CartItemEntity item, {int? maxStock}) async {
    final docRef = _cartRef().doc(item.sku);
    final existing = await docRef.get();

    if (existing.exists) {
      final currentQty = (existing.data()?['quantity'] as num?)?.toInt() ?? 0;
      final nextQty = currentQty + item.quantity;
      if (maxStock != null && nextQty > maxStock) {
        throw ServerFailure(
          maxStock == 0
              ? 'This variant is out of stock'
              : 'Only $maxStock available in stock',
        );
      }
      await docRef.update({
        'quantity': nextQty,
        'unitPrice': item.unitPrice,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      if (maxStock != null && item.quantity > maxStock) {
        throw ServerFailure(
          maxStock == 0
              ? 'This variant is out of stock'
              : 'Only $maxStock available in stock',
        );
      }
      await docRef.set({
        ...CartItemModel.toMap(item),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Future<void> updateQuantity(String sku, int count) async {
    final docRef = _cartRef().doc(sku);
    if (count < 1) {
      await docRef.delete();
      return;
    }
    await docRef.update({
      'quantity': count,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> removeItem(String sku) => _cartRef().doc(sku).delete();

  @override
  Future<void> clearCart() async {
    final ref = _cartRef();
    final snapshot = await ref.get();
    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
