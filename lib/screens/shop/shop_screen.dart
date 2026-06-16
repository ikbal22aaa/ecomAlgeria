import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/constants.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../models/category_model.dart';
import '../../widgets/product_card.dart';
import '../../widgets/loading_shimmer.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(allCategoriesProvider);
    final productsAsync = ref.watch(allProductsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Boutique'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => showSearch(
              context: context,
              delegate: _ShopSearchDelegate(ref),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          categoriesAsync.when(
            data: (categories) => _buildCategoryChips(categories, selectedCategory),
            loading: () => const SizedBox(
              height: 60,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, __) => const SizedBox(),
          ),
          Expanded(
            child: productsAsync.when(
              data: (products) {
                final filtered = selectedCategory == null
                    ? products
                    : products.where((p) => p.categoryId == selectedCategory).toList();
                if (filtered.isEmpty) {
                  return const Center(child: Text('Aucun produit trouvé'));
                }
                return GridView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.6,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => ProductCard(product: filtered[i], isGrid: true),
                );
              },
              loading: () => const ProductGridShimmer(),
              error: (_, __) => const Center(child: Text('Erreur de chargement')),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(context, 1),
    );
  }

  Widget _buildCategoryChips(List<CategoryModel> categories, String? selected) {
    return Container(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          _buildChip('Tous', selected == null, () {
            ref.read(selectedCategoryProvider.notifier).state = null;
          }),
          ...categories.map((cat) => _buildChip(
                cat.name,
                selected == cat.id,
                () {
                  ref.read(selectedCategoryProvider.notifier).state = cat.id;
                },
              )),
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, int currentIndex) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) {
        switch (i) {
          case 0: context.go(AppRoutes.home); break;
          case 1: break;
          case 2: context.go(AppRoutes.cart); break;
          case 3: context.go(AppRoutes.profile); break;
        }
      },
      items: [
        const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
        const BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Boutique'),
        const BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Panier'),
        const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
      ],
    );
  }
}

class _ShopSearchDelegate extends SearchDelegate {
  final WidgetRef ref;

  _ShopSearchDelegate(this.ref);

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildSearchList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchList(context);

  Widget _buildSearchList(BuildContext context) {
    ref.read(searchQueryProvider.notifier).state = query;
    final results = ref.watch(searchResultsProvider);

    return results.when(
      data: (products) {
        if (products.isEmpty) {
          return const Center(child: Text('Aucun résultat'));
        }
        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (_, i) => ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                products[i].imageUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.image),
                ),
              ),
            ),
            title: Text(products[i].name),
            subtitle: Text('${products[i].price.toStringAsFixed(0)} ${AppConstants.currency}'),
            onTap: () {
              close(context, null);
              context.go('/product/${products[i].id}');
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('Erreur')),
    );
  }
}
