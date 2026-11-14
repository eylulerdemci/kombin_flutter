import 'package:flutter/material.dart';

enum ClothingCategory {
  ust,
  alt,
  ayakkabi,
  disGiyim,
  aksesuar,
}

extension ClothingCategoryExtension on ClothingCategory {
  String get displayName {
    switch (this) {
      case ClothingCategory.ust:
        return 'Üst Giyim';
      case ClothingCategory.alt:
        return 'Alt Giyim';
      case ClothingCategory.ayakkabi:
        return 'Ayakkabı';
      case ClothingCategory.disGiyim:
        return 'Dış Giyim';
      case ClothingCategory.aksesuar:
        return 'Aksesuar';
    }
  }

  IconData get icon {
    switch (this) {
      case ClothingCategory.ust:
        return Icons.checkroom;
      case ClothingCategory.alt:
        return Icons.accessibility_new;
      case ClothingCategory.ayakkabi:
        return Icons.directions_walk;
      case ClothingCategory.disGiyim:
        return Icons.ac_unit; // Warmth/Outdoors
      case ClothingCategory.aksesuar:
        return Icons.watch;
    }
  }
}

class ClothingItem {
  final String id;
  final String name;
  final ClothingCategory category;
  final Color color;
  final String? imagePath;

  const ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    this.imagePath,
  });
}
