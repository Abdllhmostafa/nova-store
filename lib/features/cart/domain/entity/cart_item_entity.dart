class CartItemEntity {
  final String sku;
  final String productId;
  final String title;
  final String titleAr;
  final String imageCover;
  final String size;
  final String color;
  final String colorHex;

  /// Unit price in piasters (e.g. `89900` = `899 EGP`).
  final int unitPrice;
  final int quantity;

  const CartItemEntity({
    required this.sku,
    required this.productId,
    required this.title,
    this.titleAr = '',
    required this.imageCover,
    required this.size,
    required this.color,
    this.colorHex = '#CCCCCC',
    required this.unitPrice,
    required this.quantity,
  });

  int get lineTotal => unitPrice * quantity;
}

class CartEntity {
  final List<CartItemEntity> items;

  /// Total cart price in piasters.
  final int totalPrice;

  const CartEntity({this.items = const [], this.totalPrice = 0});

  bool get isEmpty => items.isEmpty;
  int get itemsCount => items.fold(0, (sum, i) => sum + i.quantity);
}
