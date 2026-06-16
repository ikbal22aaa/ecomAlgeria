import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

final orderServiceProvider = Provider<OrderService>((ref) => OrderService());

final userOrdersProvider =
    FutureProvider.family<List<OrderModel>, String>((ref, userId) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getOrdersByUser(userId);
});

final allOrdersProvider = FutureProvider<List<OrderModel>>((ref) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getAllOrders();
});

final orderDetailProvider =
    FutureProvider.family<OrderModel?, String>((ref, orderId) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getOrder(orderId);
});
