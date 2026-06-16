class ProductModel {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final int stockQuantity;
  final String imageUrl;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.categoryId,
    required this.name,
    this.description = '',
    required this.price,
    this.stockQuantity = 0,
    this.imageUrl = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get inStock => stockQuantity > 0;

  Map<String, dynamic> toMap() => {
    'categoryId': categoryId,
    'name': name,
    'description': description,
    'price': price,
    'stockQuantity': stockQuantity,
    'imageUrl': imageUrl,
    'createdAt': createdAt,
  };

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) =>
      ProductModel(
        id: id,
        categoryId: map['categoryId'] ?? '',
        name: map['name'] ?? '',
        description: map['description'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        stockQuantity: (map['stockQuantity'] ?? 0).toInt(),
        imageUrl: map['imageUrl'] ?? '',
        createdAt: (map['createdAt'] as DateTime?) ?? DateTime.now(),
      );
}
