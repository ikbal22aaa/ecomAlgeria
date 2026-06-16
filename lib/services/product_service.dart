import '../config/constants.dart';
import '../models/product_model.dart';
import 'firestore_service.dart';

class ProductService {
  final FirestoreService _firestoreService = FirestoreService();

  Future<List<ProductModel>> getAllProducts() =>
      _firestoreService.getCollection<ProductModel>(
        collection: AppConstants.collectionProducts,
        fromMap: ProductModel.fromMap,
        orderBy: 'createdAt',
        descending: true,
      );

  Future<List<ProductModel>> getFeaturedProducts() =>
      _firestoreService.getCollection<ProductModel>(
        collection: AppConstants.collectionProducts,
        fromMap: ProductModel.fromMap,
        orderBy: 'createdAt',
        descending: true,
        limit: 4,
      );

  Future<List<ProductModel>> getProductsByCategory(String categoryId) =>
      _firestoreService.queryCollection<ProductModel>(
        collection: AppConstants.collectionProducts,
        field: 'categoryId',
        isEqualTo: categoryId,
        fromMap: ProductModel.fromMap,
      );

  Future<List<ProductModel>> searchProducts(String query) async {
    final all = await getAllProducts();
    final lower = query.toLowerCase();
    return all.where((p) =>
        p.name.toLowerCase().contains(lower) ||
        p.description.toLowerCase().contains(lower)).toList();
  }

  Future<ProductModel?> getProduct(String id) =>
      _firestoreService.getDocument<ProductModel>(
        collection: AppConstants.collectionProducts,
        docId: id,
        fromMap: ProductModel.fromMap,
      );

  Future<void> addProduct(ProductModel product) =>
      _firestoreService.setDocument(
        collection: AppConstants.collectionProducts,
        docId: product.id,
        data: product.toMap(),
      );

  Future<String> createProduct(ProductModel product) =>
      _firestoreService.addDocument(
        collection: AppConstants.collectionProducts,
        data: product.toMap(),
      );

  Future<void> updateProduct(String id, Map<String, dynamic> data) =>
      _firestoreService.updateDocument(
        collection: AppConstants.collectionProducts,
        docId: id,
        data: data,
      );

  Future<void> deleteProduct(String id) =>
      _firestoreService.deleteDocument(
        collection: AppConstants.collectionProducts,
        docId: id,
      );

  Future<void> decrementStock(String productId, int quantity) async {
    final product = await getProduct(productId);
    if (product == null) throw Exception('Product not found');
    final newStock = product.stockQuantity - quantity;
    if (newStock < 0) throw Exception('Insufficient stock');
    await updateProduct(productId, {'stockQuantity': newStock});
  }
}
