import 'package:flutter/material.dart';
import '../models/clothing_item.dart';
import '../services/image_storage.dart';

/// Kıyafetin fotoğrafını gösterir; fotoğraf yoksa veya açılamazsa
/// kategori ikonunu gösterir.
class ClothingImage extends StatelessWidget {
  final ClothingItem item;
  final double iconSize;
  final Color? iconColor;
  final BoxFit fit;

  const ClothingImage({
    super.key,
    required this.item,
    this.iconSize = 14,
    this.iconColor,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Icon(
        item.category.icon,
        size: iconSize,
        color: iconColor ?? Colors.grey.shade700,
      ),
    );
    final provider = ImageStorage.provider(item.imagePath);
    if (provider == null) return fallback;
    return Image(
      image: provider,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
