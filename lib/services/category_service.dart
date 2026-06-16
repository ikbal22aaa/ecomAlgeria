import '../config/constants.dart';
import '../models/category_model.dart';
import 'firestore_service.dart';

class CategoryService {
  final FirestoreService _firestoreService = FirestoreService();

  Future<List<CategoryModel>> getAllCategories() =>
      _firestoreService.getCollection<CategoryModel>(
        collection: AppConstants.collectionCategories,
        fromMap: CategoryModel.fromMap,
      );

  Future<CategoryModel?> getCategory(String id) =>
      _firestoreService.getDocument<CategoryModel>(
        collection: AppConstants.collectionCategories,
        docId: id,
        fromMap: CategoryModel.fromMap,
      );

  Future<void> addCategory(CategoryModel category) =>
      _firestoreService.setDocument(
        collection: AppConstants.collectionCategories,
        docId: category.id,
        data: category.toMap(),
      );

  Future<String> createCategory(CategoryModel category) =>
      _firestoreService.addDocument(
        collection: AppConstants.collectionCategories,
        data: category.toMap(),
      );

  Future<void> updateCategory(String id, Map<String, dynamic> data) =>
      _firestoreService.updateDocument(
        collection: AppConstants.collectionCategories,
        docId: id,
        data: data,
      );

  Future<void> deleteCategory(String id) =>
      _firestoreService.deleteDocument(
        collection: AppConstants.collectionCategories,
        docId: id,
      );
}
