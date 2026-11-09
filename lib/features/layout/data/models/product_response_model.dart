import 'package:nova_store/features/layout/data/models/products_model.dart';

class ProductResponseModel {
  final int results;
  final List<ProductModel> data;
  final int numberOfPages;

  ProductResponseModel({
    required this.results,
    required this.data,
    required this.numberOfPages,
  });

  factory ProductResponseModel.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    List<ProductModel> productsList = list
        .map((i) => ProductModel.fromJson(i as Map<String, dynamic>))
        .toList();

    return ProductResponseModel(
      results: json['results'] ?? 0,
      data: productsList,
      numberOfPages: 2,
    );
  }
}
