import 'dart:math';
import '../models/clothing_colors.dart';
import '../models/clothing_item.dart';

/// Kombinin renk uyumu seviyesi.
enum HarmonyLevel { excellent, good, weak }

/// Önerinin sonucu: ya bir kombin ya da neden önerilemediğini anlatan mesaj.
class SuggestionResult {
  final Map<ClothingCategory, ClothingItem>? items;
  final String? message;

  const SuggestionResult.success(Map<ClothingCategory, ClothingItem> this.items)
    : message = null;
  const SuggestionResult.failure(String this.message) : items = null;

  bool get isSuccess => items != null;
}

/// Dolaptaki kıyafetlerden renk uyumuna göre kombin önerir.
///
/// Yöntem: Rastgele çok sayıda aday kombin üretilir, her biri renk uyumuna
/// göre puanlanır ve en yüksek puanlı olan seçilir. Üst, alt ve ayakkabı
/// zorunludur; dış giyim ve aksesuar varsa eklenebilir.
class OutfitSuggester {
  static const requiredCategories = [
    ClothingCategory.ust,
    ClothingCategory.alt,
    ClothingCategory.ayakkabi,
  ];
  static const optionalCategories = [
    ClothingCategory.disGiyim,
    ClothingCategory.aksesuar,
  ];

  final Random _random;
  final int candidateCount;

  OutfitSuggester({Random? random, this.candidateCount = 200})
    : _random = random ?? Random();

  SuggestionResult suggest(List<ClothingItem> clothes) {
    final byCategory = <ClothingCategory, List<ClothingItem>>{};
    for (final item in clothes) {
      byCategory.putIfAbsent(item.category, () => []).add(item);
    }

    final missing = requiredCategories
        .where((c) => (byCategory[c] ?? []).isEmpty)
        .toList();
    if (missing.isNotEmpty) {
      final names = missing.map((c) => c.displayName).join(', ');
      return SuggestionResult.failure(
        'Öneri için dolabına şu kategorilerden kıyafet ekle: $names',
      );
    }

    Map<ClothingCategory, ClothingItem>? best;
    var bestScore = -1 << 30;

    for (var i = 0; i < candidateCount; i++) {
      final candidate = <ClothingCategory, ClothingItem>{};
      for (final category in requiredCategories) {
        candidate[category] = _pick(byCategory[category]!);
      }
      for (final category in optionalCategories) {
        final options = byCategory[category] ?? [];
        // İsteğe bağlı parçalar her kombine eklenmez; çeşitlilik olsun diye yarı yarıya.
        if (options.isNotEmpty && _random.nextBool()) {
          candidate[category] = _pick(options);
        }
      }

      final score = scoreOutfit(candidate.values.toList());
      if (score > bestScore) {
        bestScore = score;
        best = candidate;
      }
    }

    return SuggestionResult.success(best!);
  }

  ClothingItem _pick(List<ClothingItem> items) =>
      items[_random.nextInt(items.length)];

  /// Kombindeki tüm renk çiftlerinin uyum puanlarının toplamı.
  /// Üçten fazla canlı renk varsa kombin kalabalık görüneceği için ceza verilir.
  static int scoreOutfit(List<ClothingItem> items) {
    var score = 0;
    for (var i = 0; i < items.length; i++) {
      for (var j = i + 1; j < items.length; j++) {
        score += colorHarmonyScore(items[i].color, items[j].color);
      }
    }
    final vividCount = items
        .where((item) => !isNeutralColor(item.color))
        .length;
    if (vividCount > 2) score -= 3 * (vividCount - 2);
    return score;
  }

  /// Kombinin renk uyumunu üç seviyeden birine çevirir. Puan, parça sayısına
  /// göre ortalamaya çevrilir ki 2 ve 5 parçalı kombinler kıyaslanabilsin.
  /// İki parçadan az ise değerlendirme yapılamaz (null).
  static HarmonyLevel? harmonyOf(List<ClothingItem> items) {
    if (items.length < 2) return null;
    final pairs = items.length * (items.length - 1) / 2;
    final average = scoreOutfit(items) / pairs;
    if (average >= 1.4) return HarmonyLevel.excellent;
    if (average >= 0.8) return HarmonyLevel.good;
    return HarmonyLevel.weak;
  }
}
