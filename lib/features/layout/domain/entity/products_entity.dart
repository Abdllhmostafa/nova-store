class ProductVariantEntity {
  final String sku;
  final String size;
  final String color;
  final String colorHex;
  final int stock;

  const ProductVariantEntity({
    required this.sku,
    required this.size,
    required this.color,
    required this.colorHex,
    required this.stock,
  });

  bool get inStock => stock > 0;
}

class ProductEntity {
  final String id;
  final String title;
  final String titleAr;
  final String description;
  final String categoryId;
  final String categoryName;
  final String categoryNameAr;

  /// Price in piasters (e.g. `89900` = `899 EGP`).
  final int price;

  /// Original price before discount in piasters, or `null` if not discounted.
  final int? oldPrice;

  final String imageCover;
  final List<String> images;
  final List<String> sizes;
  final List<String> colors;
  final List<String> variantKeys;
  final List<ProductVariantEntity> variants;

  /// Total stock across all variants.
  final int quantity;
  final num rating;
  final int ratingCount;
  final int sold;
  final bool isActive;
  final List<String> searchKeywords;
  final int order;

  const ProductEntity({
    required this.id,
    required this.title,
    this.titleAr = '',
    required this.description,
    this.categoryId = '',
    this.categoryName = '',
    this.categoryNameAr = '',
    required this.price,
    this.oldPrice,
    required this.imageCover,
    this.images = const [],
    this.sizes = const [],
    this.colors = const [],
    this.variantKeys = const [],
    this.variants = const [],
    this.quantity = 0,
    this.rating = 0,
    this.ratingCount = 0,
    this.sold = 0,
    this.isActive = true,
    this.searchKeywords = const [],
    this.order = 0,
  });

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  bool get inStock => quantity > 0;

  ProductVariantEntity? findVariant(String size, String color) {
    for (final v in variants) {
      if (v.size == size && v.color == color) return v;
    }
    return null;
  }
}
