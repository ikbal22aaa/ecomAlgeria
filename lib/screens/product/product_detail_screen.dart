import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/loading_shimmer.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));

    return Scaffold(
      appBar: AppBar(title: const Text('Détail du produit')),
      body: productAsync.when(
        data: (product) {
          if (product == null) {
            return const Center(child: Text('Produit non trouvé'));
          }
          return _buildContent(context, product);
        },
        loading: () => const ProductDetailShimmer(),
        error: (_, __) => const Center(child: Text('Erreur')),
      ),
      bottomNavigationBar: productAsync.valueOrNull != null
          ? _buildBottomBar(context, productAsync.valueOrNull!)
          : null,
    );
  }

  Widget _buildContent(BuildContext context, ProductModel product) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 300,
            width: double.infinity,
            color: Colors.grey[100],
            child: product.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    errorWidget: (_, __, ___) => const Icon(
                      Icons.image,
                      size: 80,
                      color: Colors.grey,
                    ),
                  )
                : const Icon(Icons.image, size: 80, color: Colors.grey),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${product.price.toStringAsFixed(0)} ${AppConstants.currency}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppTheme.accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Spacer(),
                    if (product.inStock)
                      const Chip(
                        label: Text('En stock'),
                        backgroundColor: Colors.green,
                        labelStyle: TextStyle(color: Colors.white, fontSize: 12),
                      )
                    else
                      const Chip(
                        label: Text('Rupture'),
                        backgroundColor: Colors.red,
                        labelStyle: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Stock: ${product.stockQuantity}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  product.description.isNotEmpty
                      ? product.description
                      : 'Aucune description disponible.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (product.inStock) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Quantité',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$_quantity',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        onPressed: _quantity < product.stockQuantity
                            ? () => setState(() => _quantity++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, ProductModel product) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: product.inStock ? () => _addToCart(product) : null,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            backgroundColor:
                product.inStock ? null : Colors.grey,
          ),
          child: Text(
            product.inStock ? 'Ajouter au panier' : 'Rupture de stock',
          ),
        ),
      ),
    );
  }

  Future<void> _addToCart(ProductModel product) async {
    final cart = ref.read(cartProvider.notifier);
    await cart.addItem(CartItemModel(
      productId: product.id,
      name: product.name,
      imageUrl: product.imageUrl,
      price: product.price,
      quantity: _quantity,
      maxQuantity: product.stockQuantity,
    ));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produit ajouté au panier'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
