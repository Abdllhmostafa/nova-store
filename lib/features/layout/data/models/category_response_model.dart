import 'package:nova_store/features/layout/data/models/category_model.dart';

class CategoryResponseModel {
  final int result;
  final List<CategoryModel> data;

  CategoryResponseModel({required this.result, required this.data});
  factory CategoryResponseModel.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    List<CategoryModel> categoriesList = list
        .map((i) => CategoryModel.fromJson(i))
        .toList();

    return CategoryResponseModel(
      result: json['results'] ?? 0,
      data: categoriesList,
    );
  }
}
