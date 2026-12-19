import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/features/layout/data/data_source/category_remote_data_source.dart';
import 'package:nova_store/features/layout/data/models/category_model.dart';

@LazySingleton(as: CategoryRemoteDataSource)
class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final FirebaseFirestore _firestore;

  CategoryRemoteDataSourceImpl(this._firestore);

  @override
  Future<List<CategoryModel>> getCategory() async {
    final snapshot = await _firestore
        .collection('categories')
        .orderBy('order')
        .get();

    return snapshot.docs
        .map(CategoryModel.fromFirestore)
        .where((category) => category.isActive)
        .toList();
  }
}
