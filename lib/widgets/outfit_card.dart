import 'package:flutter/material.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';
import '../services/outfit_suggester.dart';
import '../theme/app_theme.dart';
import 'clothing_image.dart';

/// Kıyafet görselini yumuşak renkli, köşeleri yuvarlak bir kutu içinde gösterir.
/// Kombin kartlarında, ana sayfada ve formlarda ortak kullanılır.
class ClothingTile extends StatelessWidget {
  final ClothingItem item;
  final double size;

  const ClothingTile({super.key, required this.item, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.tileColorFor(item.color),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClothingImage(
        item: item,
        iconSize: size * 0.4,
        iconColor: AppColors.textMuted,
      ),
    );
  }
}

/// Renk uyumu seviyesini gösteren küçük etiket.
class HarmonyBadge extends StatelessWidget {
  final List<ClothingItem> items;
  final bool expanded;

  const HarmonyBadge({super.key, required this.items, this.expanded = false});

  @override
  Widget build(BuildContext context) {
    final level = OutfitSuggester.harmonyOf(items);
    if (level == null) return const SizedBox.shrink();

    final (
      String short,
      String long,
      Color color,
      IconData icon,
    ) = switch (level) {
      HarmonyLevel.excellent => (
        'Çok uyumlu',
        'Renk uyumu: Çok iyi',
        const Color(0xFF2E7D4F),
        Icons.auto_awesome,
      ),
      HarmonyLevel.good => (
        'Uyumlu',
        'Renk uyumu: İyi',
        const Color(0xFF5B7F2E),
        Icons.thumb_up_alt_outlined,
      ),
      HarmonyLevel.weak => (
        'Renkler çatışıyor',
        'Renk uyumu: Zayıf, renkler çatışıyor olabilir',
        const Color(0xFFC0561E),
        Icons.warning_amber_rounded,
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: expanded ? 12 : 8,
        vertical: expanded ? 10 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(expanded ? 12 : 20),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Icon(icon, size: expanded ? 18 : 13, color: color),
          SizedBox(width: expanded ? 8 : 4),
          Flexible(
            child: Text(
              expanded ? long : short,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: expanded ? 13 : 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kombin listesindeki kart: ad, tarih, uyum etiketi ve parçaların görselleri.
class OutfitCard extends StatelessWidget {
  final Outfit outfit;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const OutfitCard({
    super.key,
    required this.outfit,
    this.onTap,
    this.onDelete,
  });

  static const _months = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static String formatDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          outfit.name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${outfit.items.length} parça · ${formatDate(outfit.createdDate)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  HarmonyBadge(items: outfit.items),
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Sil',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      onPressed: onDelete,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (outfit.items.isEmpty)
                const Text(
                  'Bu kombindeki tüm kıyafetler silinmiş. Düzenlemek için dokunun.',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                )
              else
                SizedBox(
                  height: 72,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 8),
                    itemCount: outfit.items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, index) =>
                        ClothingTile(item: outfit.items[index]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
