import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/shop/shop_screen.dart';
import '../screens/product/product_detail_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/checkout/checkout_screen.dart';
import '../screens/checkout/order_confirmation_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_products_screen.dart';
import '../screens/admin/admin_product_form_screen.dart';
import '../screens/admin/admin_categories_screen.dart';
import '../screens/admin/admin_orders_screen.dart';
import '../screens/profile/profile_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String shop = '/shop';
  static const String productDetail = '/product/:id';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation/:orderId';
  static const String adminDashboard = '/admin';
  static const String adminProducts = '/admin/products';
  static const String adminProductForm = '/admin/product-form';
  static const String adminProductEdit = '/admin/product-form/:id';
  static const String adminCategories = '/admin/categories';
  static const String adminOrders = '/admin/orders';
  static const String profile = '/profile';

  static final GoRouter router = GoRouter(
    initialLocation: home,
    routes: [
      GoRoute(path: login, name: 'login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: register, name: 'register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: home, name: 'home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: shop, name: 'shop', builder: (_, _) => const ShopScreen()),
      GoRoute(
        path: productDetail,
        name: 'productDetail',
        builder: (_, state) => ProductDetailScreen(
          productId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(path: cart, name: 'cart', builder: (_, _) => const CartScreen()),
      GoRoute(path: checkout, name: 'checkout', builder: (_, _) => const CheckoutScreen()),
      GoRoute(
        path: orderConfirmation,
        name: 'orderConfirmation',
        builder: (_, state) => OrderConfirmationScreen(
          orderId: state.pathParameters['orderId']!,
        ),
      ),
      GoRoute(path: adminDashboard, name: 'adminDashboard', builder: (_, _) => const AdminDashboardScreen()),
      GoRoute(path: adminProducts, name: 'adminProducts', builder: (_, _) => const AdminProductsScreen()),
      GoRoute(
        path: adminProductForm,
        name: 'adminProductForm',
        builder: (_, _) => const AdminProductFormScreen(),
      ),
      GoRoute(
        path: adminProductEdit,
        name: 'adminProductEdit',
        builder: (_, state) => AdminProductFormScreen(
          productId: state.pathParameters['id'],
        ),
      ),
      GoRoute(path: adminCategories, name: 'adminCategories', builder: (_, _) => const AdminCategoriesScreen()),
      GoRoute(path: adminOrders, name: 'adminOrders', builder: (_, _) => const AdminOrdersScreen()),
      GoRoute(path: profile, name: 'profile', builder: (_, _) => const ProfileScreen()),
    ],
  );
}
