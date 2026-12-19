class CategoryEntity {
  final String id;
  final String name;
  final String nameAr;
  final String imageUrl;
  final int order;
  final bool isActive;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.nameAr = '',
    required this.imageUrl,
    this.order = 0,
    this.isActive = true,
  });
}
