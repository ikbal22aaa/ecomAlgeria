import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/constants.dart';
import '../models/order_model.dart';
import 'firestore_service.dart';

class OrderService {
  final FirestoreService _firestoreService = FirestoreService();

  Future<List<OrderModel>> getOrdersByUser(String userId) =>
      _firestoreService.queryCollection<OrderModel>(
        collection: AppConstants.collectionOrders,
        field: 'userId',
        isEqualTo: userId,
        fromMap: OrderModel.fromMap,
        orderBy: 'createdAt',
      );

  Future<List<OrderModel>> getAllOrders() =>
      _firestoreService.getCollection<OrderModel>(
        collection: AppConstants.collectionOrders,
        fromMap: OrderModel.fromMap,
        orderBy: 'createdAt',
        descending: true,
      );

  Future<OrderModel?> getOrder(String id) =>
      _firestoreService.getDocument<OrderModel>(
        collection: AppConstants.collectionOrders,
        docId: id,
        fromMap: OrderModel.fromMap,
      );

  Future<String> createOrder(OrderModel order) async {
    final docRef = await FirebaseFirestore.instance
        .collection(AppConstants.collectionOrders)
        .add(order.toMap());
    return docRef.id;
  }

  Future<void> updateOrderStatus(String orderId, String status) =>
      _firestoreService.updateDocument(
        collection: AppConstants.collectionOrders,
        docId: orderId,
        data: {'status': status},
      );

  Future<int> getOrdersCount() async {
    final snapshot = await FirebaseFirestore.instance
        .collection(AppConstants.collectionOrders)
        .count()
        .get();
    return snapshot.count ?? 0;
  }
}
