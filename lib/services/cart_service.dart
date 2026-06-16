import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';

class CartService {
  List<CartItemModel> _items = [];
  static const String _storageKey = 'cart_items';

  List<CartItemModel> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get total => _items.fold(0.0, (sum, item) => sum + item.total);

  bool get isEmpty => _items.isEmpty;

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);
    if (data != null) {
      final list = jsonDecode(data) as List;
      _items = list.map((e) => CartItemModel.fromMap(e as Map<String, dynamic>)).toList();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_items.map((e) => e.toMap()).toList());
    await prefs.setString(_storageKey, data);
  }

  Future<void> addItem(CartItemModel item) async {
    final index = _items.indexWhere((i) => i.productId == item.productId);
    if (index >= 0) {
      final newQty = _items[index].quantity + item.quantity;
      _items[index].quantity =
          newQty > _items[index].maxQuantity ? _items[index].maxQuantity : newQty;
    } else {
      _items.add(item);
    }
    await _save();
  }

  Future<void> removeItem(String productId) async {
    _items.removeWhere((i) => i.productId == productId);
    await _save();
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final index = _items.indexWhere((i) => i.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
    }
    await _save();
  }

  Future<void> clear() async {
    _items.clear();
    await _save();
  }
}
