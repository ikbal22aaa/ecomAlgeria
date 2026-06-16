import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../models/category_model.dart';
import '../config/routes.dart';

class CategoryGrid extends StatelessWidget {
  final List<CategoryModel> categories;

  const CategoryGrid({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: GestureDetector(
            onTap: () => context.go(AppRoutes.shop),
            child: Container(
              width: 80,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getCategoryIcon(categories[i].name),
                    color: AppTheme.primaryColor,
                    size: 28,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    categories[i].name,
                    style: const TextStyle(fontSize: 11),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'electronics':
      case 'électronique':
        return Icons.devices;
      case 'clothing':
      case 'vêtements':
      case 'mode':
        return Icons.checkroom;
      case 'food':
      case 'alimentation':
        return Icons.restaurant;
      case 'home':
      case 'maison':
        return Icons.home;
      case 'sports':
      case 'sport':
        return Icons.sports_soccer;
      case 'beauty':
      case 'beauté':
        return Icons.spa;
      case 'books':
      case 'livres':
        return Icons.book;
      default:
        return Icons.category;
    }
  }
}
