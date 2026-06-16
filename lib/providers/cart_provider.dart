import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item_model.dart';
import '../services/cart_service.dart';

final cartServiceProvider = Provider<CartService>((ref) => CartService());

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItemModel>>(
  (ref) => CartNotifier(ref.watch(cartServiceProvider)),
);

class CartNotifier extends StateNotifier<List<CartItemModel>> {
  final CartService _cartService;

  CartNotifier(this._cartService) : super([]) {
    _init();
  }

  Future<void> _init() async {
    await _cartService.loadCart();
    state = [..._cartService.items];
  }

  int get itemCount => _cartService.itemCount;
  double get total => _cartService.total;
  bool get isEmpty => _cartService.isEmpty;

  Future<void> addItem(CartItemModel item) async {
    await _cartService.addItem(item);
    state = [..._cartService.items];
  }

  Future<void> removeItem(String productId) async {
    await _cartService.removeItem(productId);
    state = [..._cartService.items];
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    await _cartService.updateQuantity(productId, quantity);
    state = [..._cartService.items];
  }

  Future<void> clear() async {
    await _cartService.clear();
    state = [];
  }
}

final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.total);
});
