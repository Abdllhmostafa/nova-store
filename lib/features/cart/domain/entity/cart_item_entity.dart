class CartItemEntity {
  final String productId;
  final String title;
  final String imageCover;
  final num price;
  final int quantity;

  const CartItemEntity({
    required this.productId,
    required this.title,
    required this.imageCover,
    required this.price,
    required this.quantity,
  });
}

class CartEntity {
  final List<CartItemEntity> items;
  final num totalPrice;

  const CartEntity({this.items = const [], this.totalPrice = 0});

  bool get isEmpty => items.isEmpty;
  int get itemsCount => items.fold(0, (sum, i) => sum + i.quantity);
}
