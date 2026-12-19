import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nova_store/features/layout/domain/entity/categories_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    super.nameAr = '',
    required super.imageUrl,
    super.order = 0,
    super.isActive = true,
  });

  factory CategoryModel.fromMap(String id, Map<String, dynamic> map) {
    return CategoryModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      nameAr: (map['nameAr'] as String?) ?? '',
      imageUrl: (map['imageUrl'] as String?) ?? '',
      order: (map['order'] as num?)?.toInt() ?? 0,
      isActive: (map['isActive'] as bool?) ?? true,
    );
  }

  factory CategoryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return CategoryModel.fromMap(doc.id, doc.data() ?? const {});
  }
}
