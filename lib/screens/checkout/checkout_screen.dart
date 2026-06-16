import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/payment_service.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _paymentMethod = 'cod';
  bool _isProcessing = false;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final userAsync = ref.watch(authStateProvider);

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Commande')),
        body: const Center(child: Text('Votre panier est vide')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Commande')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Adresse de livraison',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  hintText: 'Entrez votre adresse',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                maxLines: 2,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Adresse requise' : null,
              ),
              const SizedBox(height: 24),
              Text('Mode de paiement',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text('Paiement à la livraison'),
                      subtitle: const Text('Payez en espèces à la réception'),
                      value: 'cod',
                      groupValue: _paymentMethod,
                      onChanged: (v) =>
                          setState(() => _paymentMethod = v!),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text('PayPal'),
                      subtitle: const Text('Paiement en ligne sécurisé'),
                      value: 'paypal',
                      groupValue: _paymentMethod,
                      onChanged: (v) =>
                          setState(() => _paymentMethod = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Récapitulatif',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ...cart.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.name} x${item.quantity}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                Text(
                                  '${(item.price * item.quantity).toStringAsFixed(0)} ${AppConstants.currency}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          )),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total',
                              style: Theme.of(context).textTheme.titleLarge),
                          Text(
                            '${total.toStringAsFixed(0)} ${AppConstants.currency}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: AppTheme.accentColor,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _isProcessing ? null : () => _placeOrder(userAsync.valueOrNull?.id),
            child: _isProcessing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child:
                        CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Confirmer la commande'),
          ),
        ),
      ),
    );
  }

  Future<void> _placeOrder(String? userId) async {
    if (!_formKey.currentState!.validate()) return;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez vous connecter')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final cart = ref.read(cartProvider);
      final cartNotifier = ref.read(cartProvider.notifier);

      String? paypalId;
      if (_paymentMethod == 'paypal') {
        final paymentService = PaymentService();
        paypalId = await paymentService.createPayPalOrder(cart);
      }

      final order = OrderModel(
        id: '',
        userId: userId,
        totalPrice: cartNotifier.total,
        paymentMethod: _paymentMethod,
        paypalOrderId: paypalId,
        shippingAddress: _addressController.text.trim(),
        items: cart
            .map((item) => OrderItem(
                  productId: item.productId,
                  productName: item.name,
                  quantity: item.quantity,
                  price: item.price,
                ))
            .toList(),
      );

      final orderService = ref.read(orderServiceProvider);
      final orderId = await orderService.createOrder(order);
      await cartNotifier.clear();

      if (mounted) {
        context.go('/order-confirmation/$orderId');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }
}
