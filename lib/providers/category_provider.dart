import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';
import '../services/upload_service.dart';

final categoryServiceProvider = Provider<CategoryService>((ref) => CategoryService());

final allCategoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  final categoryService = ref.watch(categoryServiceProvider);
  return categoryService.getAllCategories();
});

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final uploadServiceProvider = Provider<UploadService>((ref) => UploadService());
