import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final IconData icon;

  /// Asset path to the category image, e.g. 'assets/images/categories/c1.png'.
  /// When non-null, UI may render this image instead of (or alongside) [icon].
  final String? image;

  /// Display order in Firestore lists; lower values appear first.
  final int? order;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    this.image,
    this.order,
  });

  /// Curated const icon map so icons remain safe under Flutter icon tree-shaking.
  static const Map<String, IconData> iconOptions = {
    'sports_tennis': Icons.sports_tennis,
    'sports_baseball': Icons.sports_baseball,
    'directions_run': Icons.directions_run,
    'backpack': Icons.backpack,
    'watch': Icons.watch,
    'sports': Icons.sports,
    'fitness_center': Icons.fitness_center,
    'checkroom': Icons.checkroom,
    'shopping_bag': Icons.shopping_bag,
    'local_offer': Icons.local_offer,
    'shield': Icons.shield,
    'water_drop': Icons.water_drop,
    'inventory_2': Icons.inventory_2,
    'category': Icons.category,
  };

  static IconData iconForKey(String? key) {
    if (key == null) return Icons.category;
    return iconOptions[key] ?? Icons.category;
  }

  static String iconKeyFor(IconData icon) {
    for (final entry in iconOptions.entries) {
      if (entry.value.codePoint == icon.codePoint &&
          entry.value.fontFamily == icon.fontFamily) {
        return entry.key;
      }
    }
    return 'category';
  }

  factory Category.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final rawName = (data['name'] as String? ?? '').trim();
    final rawImage = (data['image'] as String?)?.trim();
    return Category(
      id: id,
      name: rawName.isEmpty ? 'Unnamed' : rawName,
      icon: iconForKey(data['iconKey'] as String?),
      image: (rawImage == null || rawImage.isEmpty) ? null : rawImage,
      order: (data['order'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toFirestore({String? createdBy}) {
    return {
      'name': name.trim(),
      'iconKey': iconKeyFor(icon),
      'image': image,
      if (order != null) 'order': order,
      if (createdBy != null) 'createdBy': createdBy,
    };
  }
}
