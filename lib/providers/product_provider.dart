import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

final productServiceProvider = Provider<ProductService>((ref) => ProductService());

final allProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  final productService = ref.watch(productServiceProvider);
  return productService.getAllProducts();
});

final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  final productService = ref.watch(productServiceProvider);
  return productService.getFeaturedProducts();
});

final productsByCategoryProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, categoryId) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProductsByCategory(categoryId);
});

final productDetailProvider =
    FutureProvider.family<ProductModel?, String>((ref, productId) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProduct(productId);
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<ProductModel>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return Future.value([]);
  final productService = ref.watch(productServiceProvider);
  return productService.searchProducts(query);
});
