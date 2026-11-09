class ProductEntity {
  final String id;
  final String title;
  final String description;
  final String imageCover;
  final num price;
  final num? priceAfterDiscount;
  final num ratingsAverage;
  final String? categoryId;
  final String? categoryName;
  final List<String> images;
  final String? brandName;
  final int quantity;
  final int sold;
  final int ratingsQuantity;

  ProductEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.imageCover,
    required this.price,
    this.priceAfterDiscount,
    required this.ratingsAverage,
    this.categoryId,
    this.categoryName,
    this.images = const [],
    this.brandName,
    this.quantity = 0,
    this.sold = 0,
    this.ratingsQuantity = 0,
  });
}
