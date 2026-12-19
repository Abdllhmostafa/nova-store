import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';

class ProductVariantModel extends ProductVariantEntity {
  const ProductVariantModel({
    required super.sku,
    required super.size,
    required super.color,
    required super.colorHex,
    required super.stock,
  });

  factory ProductVariantModel.fromMap(Map<String, dynamic> map) {
    return ProductVariantModel(
      sku: (map['sku'] as String?) ?? '',
      size: (map['size'] as String?) ?? '',
      color: (map['color'] as String?) ?? '',
      colorHex: (map['colorHex'] as String?) ?? '#CCCCCC',
      stock: (map['stock'] as num?)?.toInt() ?? 0,
    );
  }
}

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.title,
    super.titleAr = '',
    required super.description,
    super.categoryId = '',
    super.categoryName = '',
    super.categoryNameAr = '',
    required super.price,
    super.oldPrice,
    required super.imageCover,
    super.images = const [],
    super.sizes = const [],
    super.colors = const [],
    super.variantKeys = const [],
    super.variants = const [],
    super.quantity = 0,
    super.rating = 0,
    super.ratingCount = 0,
    super.sold = 0,
    super.isActive = true,
    super.searchKeywords = const [],
    super.order = 0,
  });

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    final rawVariants = map['variants'] as List? ?? const [];
    final variants = rawVariants
        .whereType<Map>()
        .map(
          (v) => ProductVariantModel.fromMap(
            v.map((key, value) => MapEntry(key.toString(), value)),
          ),
        )
        .toList();

    final calculatedQty = variants.isNotEmpty
        ? variants.fold<int>(0, (total, v) => total + v.stock)
        : ((map['quantity'] as num?)?.toInt() ?? 0);

    return ProductModel(
      id: id,
      title: (map['title'] as String?) ?? '',
      titleAr: (map['titleAr'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      categoryId: (map['categoryId'] as String?) ?? '',
      categoryName: (map['categoryName'] as String?) ?? '',
      categoryNameAr: (map['categoryNameAr'] as String?) ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      oldPrice: (map['oldPrice'] as num?)?.toInt(),
      imageCover: (map['imageCover'] as String?) ?? '',
      images: (map['images'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      sizes: (map['sizes'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      colors: (map['colors'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      variantKeys: (map['variantKeys'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      variants: variants,
      quantity: (map['quantity'] as num?)?.toInt() ?? calculatedQty,
      rating: (map['rating'] as num?) ?? 0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      sold: (map['sold'] as num?)?.toInt() ?? 0,
      isActive: (map['isActive'] as bool?) ?? true,
      searchKeywords: (map['searchKeywords'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      order: (map['order'] as num?)?.toInt() ?? 0,
    );
  }

  factory ProductModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ProductModel.fromMap(doc.id, doc.data() ?? const {});
  }
}
