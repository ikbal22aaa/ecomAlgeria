import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:badges/badges.dart' as badges;
import '../../config/constants.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/category_grid.dart';
import '../../widgets/loading_shimmer.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final featuredProducts = ref.watch(featuredProductsProvider);
    final categories = ref.watch(allCategoriesProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, authState.valueOrNull, cartCount, ref),
              _buildHeroSection(context),
              _buildSection(
                context,
                'Catégories',
                () => context.go(AppRoutes.shop),
              ),
              categories.when(
                data: (cats) => CategoryGrid(categories: cats),
                loading: () => const SizedBox(
                  height: 120,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => const SizedBox(),
              ),
              _buildSection(
                context,
                'Produits récents',
                () => context.go(AppRoutes.shop),
              ),
              featuredProducts.when(
                data: (products) => _buildProductList(context, products),
                loading: () => const ProductGridShimmer(),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, 0),
    );
  }

  Widget _buildHeader(BuildContext context, dynamic user, int cartCount, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: const BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bienvenue 👋',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.white70),
                  ),
                  Text(
                    user?.username ?? 'Invité',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.search, color: Colors.white),
                    onPressed: () => showSearch(
                      context: context,
                      delegate: _ProductSearchDelegate(ref),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined,
                        color: Colors.white),
                    onPressed: () => context.go(AppRoutes.cart),
                  ),
                  badges.Badge(
                    badgeContent: Text(
                      '$cartCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                    badgeStyle: const badges.BadgeStyle(
                      badgeColor: AppTheme.accentColor,
                    ),
                    child: Container(),
                  ),
                  if (user != null)
                    IconButton(
                      icon: const Icon(Icons.person_outline,
                          color: Colors.white),
                      onPressed: () => context.go(AppRoutes.profile),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

Widget _buildHeroSection(BuildContext context) {
  return Container(
    margin: const EdgeInsets.all(16),
    height: 160,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        colors: [AppTheme.secondaryColor, AppTheme.primaryColor],
      ),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -20,
          top: -20,
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 180,
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Nouvelle Collection',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Découvrez nos nouveaux produits',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.shop),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentColor,
                  foregroundColor: AppTheme.primaryColor,
                ),
                child: const Text('Acheter maintenant'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _buildSection(
      BuildContext context, String title, VoidCallback onSeeAll) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: Theme.of(context).textTheme.titleLarge),
          TextButton(
            onPressed: onSeeAll,
            child: const Text('Voir tout'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(BuildContext context, List<ProductModel> products) {
    return SizedBox(
      height: 260,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: products.length,
        itemBuilder: (_, i) => ProductCard(product: products[i]),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, int currentIndex) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) {
        switch (i) {
          case 0:
            break;
          case 1:
            context.go(AppRoutes.shop);
            break;
          case 2:
            context.go(AppRoutes.cart);
            break;
          case 3:
            context.go(AppRoutes.profile);
            break;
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

class _ProductSearchDelegate extends SearchDelegate {
  final WidgetRef ref;

  _ProductSearchDelegate(this.ref);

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
