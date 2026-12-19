import 'package:injectable/injectable.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';

@injectable
class SearchProductsUseCase {
  List<ProductEntity> call(List<ProductEntity> products, String query) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return [];

    return products.where((p) {
      final haystack = [
        p.title,
        p.titleAr,
        p.categoryName,
        p.categoryNameAr,
        ...p.colors,
        ...p.searchKeywords,
      ].join(' ').toLowerCase();
      return words.every(haystack.contains);
    }).toList();
  }
}
