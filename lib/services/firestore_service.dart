import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<T>> getCollection<T>({
    required String collection,
    required T Function(String id, Map<String, dynamic> data) fromMap,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    Query query = _firestore.collection(collection);
    if (orderBy != null) query = query.orderBy(orderBy, descending: descending);
    if (limit != null) query = query.limit(limit);
    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  Future<T?> getDocument<T>({
    required String collection,
    required String docId,
    required T Function(String id, Map<String, dynamic> data) fromMap,
  }) async {
    final doc = await _firestore.collection(collection).doc(docId).get();
    if (!doc.exists) return null;
    return fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  Future<void> setDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection(collection).doc(docId).set(data);
  }

  Future<String> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    final doc = await _firestore.collection(collection).add(data);
    return doc.id;
  }

  Future<void> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection(collection).doc(docId).update(data);
  }

  Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    await _firestore.collection(collection).doc(docId).delete();
  }

  Future<List<T>> queryCollection<T>({
    required String collection,
    required String field,
    required dynamic isEqualTo,
    required T Function(String id, Map<String, dynamic> data) fromMap,
    String? orderBy,
  }) async {
    Query query =
        _firestore.collection(collection).where(field, isEqualTo: isEqualTo);
    if (orderBy != null) query = query.orderBy(orderBy);
    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  Stream<List<T>> streamCollection<T>({
    required String collection,
    required T Function(String id, Map<String, dynamic> data) fromMap,
    String? orderBy,
    bool descending = false,
  }) {
    Query query = _firestore.collection(collection);
    if (orderBy != null) query = query.orderBy(orderBy, descending: descending);
    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }
}
