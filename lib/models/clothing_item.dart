import 'package:flutter/material.dart';

enum ClothingCategory { ust, alt, ayakkabi, disGiyim, aksesuar }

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
        return Icons.ac_unit;
      case ClothingCategory.aksesuar:
        return Icons.watch;
    }
  }

  /// Veritabanındaki metin değerini kategoriye çevirir.
  /// Bilinmeyen bir değer gelirse uygulama çökmesin diye "Üst Giyim" döner.
  static ClothingCategory fromName(String name) {
    return ClothingCategory.values.firstWhere(
      (c) => c.name == name,
      orElse: () => ClothingCategory.ust,
    );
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

  ClothingItem copyWith({
    String? name,
    ClothingCategory? category,
    Color? color,
    String? imagePath,
    bool clearImage = false,
  }) {
    return ClothingItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    );
  }

  bool get hasImage => imagePath != null && imagePath!.isNotEmpty;

  /// Beyaz gibi açık renklerde ikonun görünmesi için koyu bir renk döner.
  bool get isLightColor => color.computeLuminance() > 0.8;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'category': category.name,
    'color': color.toARGB32(),
    'imagePath': imagePath,
  };

  factory ClothingItem.fromMap(Map<String, Object?> map) => ClothingItem(
    id: map['id'] as String,
    name: map['name'] as String,
    category: ClothingCategoryExtension.fromName(map['category'] as String),
    color: Color(map['color'] as int),
    imagePath: map['imagePath'] as String?,
  );
}
