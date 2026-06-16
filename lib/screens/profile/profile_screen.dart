import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/order_status_chip.dart';
import '../../widgets/empty_state.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        actions: [
          if (authState.valueOrNull?.isAdmin == true)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () => context.go(AppRoutes.adminDashboard),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authServiceProvider).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
      body: authState.when(
        data: (user) {
          if (user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_outline, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.login),
                    child: const Text('Se connecter'),
                  ),
                ],
              ),
            );
          }
          return _buildProfileContent(context, ref, user);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Erreur')),
      ),
    );
  }

  Widget _buildProfileContent(
      BuildContext context, WidgetRef ref, dynamic user) {
    final ordersAsync = ref.watch(userOrdersProvider(user.id));

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: AppTheme.accentColor,
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  user.username,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Informations personnelles',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.phone, 'Téléphone', user.phone),
                    _buildInfoRow(
                        Icons.location_on, 'Adresse', user.address),
                    _buildInfoRow(
                        Icons.calendar_today,
                        'Membre depuis',
                        DateFormat('dd/MM/yyyy').format(user.createdAt)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Mes commandes',
                style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          ordersAsync.when(
            data: (orders) {
              if (orders.isEmpty) {
                return const EmptyState(
                  icon: Icons.receipt_long,
                  title: 'Aucune commande',
                  subtitle: 'Vous n\'avez pas encore de commandes',
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: orders.length,
                itemBuilder: (_, i) => _buildOrderItem(context, orders[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('Erreur')),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(color: AppTheme.textSecondary)),
          Expanded(child: Text(value.isEmpty ? 'Non renseigné' : value)),
        ],
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, OrderModel order) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor,
          child: Text(
            '#${order.id.substring(0, 4)}',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        title: Text('${order.totalPrice.toStringAsFixed(0)} DA'),
        subtitle: Row(
          children: [
            OrderStatusChip(status: order.status),
            const SizedBox(width: 8),
            Text(DateFormat('dd/MM/yyyy').format(order.createdAt),
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          showModalBottomSheet(
            context: context,
            builder: (_) => _buildOrderDetail(context, order),
          );
        },
      ),
    );
  }

  Widget _buildOrderDetail(BuildContext context, OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Commande #${order.id.substring(0, 8)}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              OrderStatusChip(status: order.status),
              const Spacer(),
              Text(DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt)),
            ],
          ),
          const Divider(),
          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                          '${item.productName} x${item.quantity}'),
                    ),
                    Text('${item.total.toStringAsFixed(0)} DA'),
                  ],
                ),
              )),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${order.totalPrice.toStringAsFixed(0)} DA',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentColor)),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
