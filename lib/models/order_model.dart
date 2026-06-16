class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;

  OrderItem({
    required this.productId,
    this.productName = '',
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'price': price,
  };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
    productId: map['productId'] ?? '',
    productName: map['productName'] ?? '',
    quantity: (map['quantity'] ?? 1).toInt(),
    price: (map['price'] ?? 0).toDouble(),
  );

  double get total => quantity * price;
}

class OrderModel {
  final String id;
  final String userId;
  final double totalPrice;
  final String status;
  final String paymentMethod;
  final String? paypalOrderId;
  final String shippingAddress;
  final List<OrderItem> items;
  final DateTime createdAt;

  static const List<String> statuses = [
    'en_attente',
    'expediee',
    'livree',
    'annulee',
  ];

  OrderModel({
    required this.id,
    required this.userId,
    required this.totalPrice,
    this.status = 'en_attente',
    this.paymentMethod = 'cod',
    this.paypalOrderId,
    this.shippingAddress = '',
    required this.items,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'totalPrice': totalPrice,
    'status': status,
    'paymentMethod': paymentMethod,
    'paypalOrderId': paypalOrderId,
    'shippingAddress': shippingAddress,
    'items': items.map((i) => i.toMap()).toList(),
    'createdAt': createdAt,
  };

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) =>
      OrderModel(
        id: id,
        userId: map['userId'] ?? '',
        totalPrice: (map['totalPrice'] ?? 0).toDouble(),
        status: map['status'] ?? 'en_attente',
        paymentMethod: map['paymentMethod'] ?? 'cod',
        paypalOrderId: map['paypalOrderId'],
        shippingAddress: map['shippingAddress'] ?? '',
        items: (map['items'] as List? ?? [])
            .map((i) => OrderItem.fromMap(i as Map<String, dynamic>))
            .toList(),
        createdAt: (map['createdAt'] as DateTime?) ?? DateTime.now(),
      );
}
