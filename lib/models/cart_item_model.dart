class CartItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  int quantity;
  final int maxQuantity;

  CartItemModel({
    required this.productId,
    required this.name,
    this.imageUrl = '',
    required this.price,
    required this.quantity,
    this.maxQuantity = 99,
  });

  double get total => price * quantity;

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'name': name,
    'imageUrl': imageUrl,
    'price': price,
    'quantity': quantity,
    'maxQuantity': maxQuantity,
  };

  factory CartItemModel.fromMap(Map<String, dynamic> map) => CartItemModel(
    productId: map['productId'] as String,
    name: map['name'] as String,
    imageUrl: (map['imageUrl'] as String?) ?? '',
    price: (map['price'] as num).toDouble(),
    quantity: map['quantity'] as int,
    maxQuantity: (map['maxQuantity'] as int?) ?? 99,
  );
}
