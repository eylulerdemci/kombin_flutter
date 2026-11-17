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
    final file = ImageStorage.resolve(item.imagePath);
    if (file == null) return fallback;
    return Image.file(
      file,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}

/// Ana sayfa ve kombin kartlarında kullanılan küçük kıyafet etiketi.
/// (Daha önce iki ekranda aynı kod ayrı ayrı yazılmıştı.)
class ClothingChip extends StatelessWidget {
  final ClothingItem item;
  final double fontSize;

  const ClothingChip({super.key, required this.item, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: ClipOval(child: ClothingImage(item: item, iconSize: 12)),
          ),
          const SizedBox(width: 6),
          // Uzun kıyafet adları satırdan taşmasın diye kısaltılır.
          Flexible(
            child: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: fontSize, color: Colors.grey.shade800),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300, width: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
