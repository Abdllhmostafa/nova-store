import 'package:nova_store/features/layout/domain/entity/products_entity.dart';

class ProductModel extends ProductEntity {
  ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.imageCover,
    required super.price,
    super.priceAfterDiscount,
    required super.ratingsAverage,
    super.categoryId,
    super.categoryName,
    super.images,
    super.brandName,
    super.quantity,
    super.sold,
    super.ratingsQuantity,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    final brand = json['brand'];
    return ProductModel(
      id: json['id'] ?? json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageCover: json['imageCover'] ?? '',
      price: json['price'] ?? 0,
      priceAfterDiscount: json['priceAfterDiscount'],
      ratingsAverage: json['ratingsAverage'] ?? 0,
      categoryId: category is Map ? category['_id'] : null,
      categoryName: category is Map ? category['name'] : null,
      images: (json['images'] as List? ?? []).map((e) => e.toString()).toList(),
      brandName: brand is Map ? brand['name'] : null,
      quantity: json['quantity'] ?? 0,
      sold: json['sold'] ?? 0,
      ratingsQuantity: json['ratingsQuantity'] ?? 0,
    );
  }
}
