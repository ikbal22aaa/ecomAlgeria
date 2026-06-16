import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/order_status_chip.dart';
import '../../widgets/empty_state.dart';

class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(allOrdersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Commandes')),
      body: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long,
              title: 'Aucune commande',
              subtitle: 'Les commandes apparaîtront ici',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: orders.length,
            itemBuilder: (_, i) => _buildOrderItem(context, ref, orders[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Erreur')),
      ),
    );
  }

  Widget _buildOrderItem(
      BuildContext context, WidgetRef ref, OrderModel order) {
    return Card(
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor,
          child: Text(
            '#${order.id.substring(0, 4)}',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        title: Text(
          '${order.totalPrice.toStringAsFixed(0)} DA',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            OrderStatusChip(status: order.status),
            const SizedBox(width: 8),
            Text(
              _formatDate(order.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                Text('Client ID: ${order.userId}',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text('Adresse: ${order.shippingAddress}',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(
                  'Paiement: ${order.paymentMethod == 'cod' ? 'À la livraison' : 'PayPal'}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text('Articles:',
                    style: Theme.of(context).textTheme.titleLarge),
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(left: 16, top: 4),
                      child: Text(
                        '${item.productName} x${item.quantity} - ${item.total.toStringAsFixed(0)} DA',
                      ),
                    )),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _buildStatusButton(context, ref, order, 'expediee'),
                    const SizedBox(width: 8),
                    _buildStatusButton(context, ref, order, 'livree'),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton(
      BuildContext context, WidgetRef ref, OrderModel order, String status) {
    final label = status == 'expediee' ? 'Expédier' : 'Livrer';
    return OutlinedButton(
      onPressed: order.status == 'en_attente' && status == 'expediee' ||
              order.status == 'expediee' && status == 'livree'
          ? () async {
              await ref
                  .read(orderServiceProvider)
                  .updateOrderStatus(order.id, status);
              if (status == 'expediee') {
                for (final item in order.items) {
                  try {
                    await ref
                        .read(productServiceProvider)
                        .decrementStock(item.productId, item.quantity);
                  } catch (_) {}
                }
              }
              ref.invalidate(allOrdersProvider);
            }
          : null,
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
