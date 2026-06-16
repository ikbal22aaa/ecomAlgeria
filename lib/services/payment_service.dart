import '../models/cart_item_model.dart';

class PaymentService {
  Future<String> createPayPalOrder(List<CartItemModel> items) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'paypal_order_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<bool> capturePayPalOrder(String orderId) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}
