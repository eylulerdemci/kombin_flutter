import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kombin_flutter/models/clothing_colors.dart';
import 'package:kombin_flutter/models/clothing_item.dart';
import 'package:kombin_flutter/services/color_extractor.dart';
import 'package:kombin_flutter/services/outfit_suggester.dart';
import 'package:kombin_flutter/utils/text_utils.dart';

ClothingItem item(String id, ClothingCategory category, Color color) =>
    ClothingItem(id: id, name: id, category: category, color: color);

void main() {
  group('Renk uyumu', () {
    test('siyah, beyaz, bej ve lacivert nötr kabul edilir', () {
      for (final name in [
        'Siyah',
        'Beyaz',
        'Gri',
        'Bej',
        'Lacivert',
        'Kahverengi',
      ]) {
        final color = presetColors.firstWhere((p) => p.name == name).color;
        expect(isNeutralColor(color), isTrue, reason: name);
      }
    });

    test('kırmızı ve yeşil gibi canlı renkler nötr değildir', () {
      expect(isNeutralColor(const Color(0xFFC62828)), isFalse);
      expect(isNeutralColor(const Color(0xFF2E7D32)), isFalse);
    });

    test('nötr + renkli, iki çatışan canlı renkten daha uyumludur', () {
      const black = Color(0xFF000000);
      const red = Color(0xFFC62828);
      const purple = Color(0xFF6A1B9A);
      const mustard = Color(0xFFFFA000);
      expect(
        colorHarmonyScore(black, red),
        greaterThan(colorHarmonyScore(purple, mustard)),
      );
    });

    test('en yakın hazır renk bulunur', () {
      expect(nearestPresetColor(const Color(0xFF0A0A0A)).name, 'Siyah');
      expect(nearestPresetColor(const Color(0xFFD0B090)).name, 'Bej');
    });
  });

  group('Kombin önerisi', () {
    test('üst, alt veya ayakkabı eksikse açıklayıcı mesaj döner', () {
      final result = OutfitSuggester().suggest([
        item('t', ClothingCategory.ust, Colors.black),
      ]);
      expect(result.isSuccess, isFalse);
      expect(result.message, contains('Alt Giyim'));
      expect(result.message, contains('Ayakkabı'));
    });

    test('zorunlu kategorilerin hepsinden bir parça seçer', () {
      final clothes = [
        item('t1', ClothingCategory.ust, Colors.white),
        item('t2', ClothingCategory.ust, Colors.black),
        item('p1', ClothingCategory.alt, const Color(0xFF1A237E)),
        item('s1', ClothingCategory.ayakkabi, Colors.white),
      ];
      final result = OutfitSuggester(random: Random(1)).suggest(clothes);

      expect(result.isSuccess, isTrue);
      expect(
        result.items!.keys,
        containsAll(OutfitSuggester.requiredCategories),
      );
    });

    test('çatışan renk yerine uyumlu rengi tercih eder', () {
      const purple = Color(0xFF6A1B9A);
      final clothes = [
        item('mor-ust', ClothingCategory.ust, purple),
        item('mor-alt', ClothingCategory.alt, purple),
        item('hardal-alt', ClothingCategory.alt, const Color(0xFFFFA000)),
        item('siyah-ayakkabi', ClothingCategory.ayakkabi, Colors.black),
      ];
      final result = OutfitSuggester(random: Random(7)).suggest(clothes);

      expect(result.items![ClothingCategory.alt]!.id, 'mor-alt');
    });
  });

  group('Fotoğraftan renk', () {
    /// [size]x[size] boyutunda, ortasında [fg] renkli bir kare,
    /// çevresi [bg] renkli sahte bir fotoğraf üretir.
    Uint8List fakePhoto(
      int size,
      List<int> bg,
      List<int> fg, {
      double from = 0.25,
      double to = 0.75,
    }) {
      final pixels = Uint8List(size * size * 4);
      for (var y = 0; y < size; y++) {
        for (var x = 0; x < size; x++) {
          final i = (y * size + x) * 4;
          final inside =
              x >= size * from &&
              x < size * to &&
              y >= size * from &&
              y < size * to;
          final c = inside ? fg : bg;
          pixels[i] = c[0];
          pixels[i + 1] = c[1];
          pixels[i + 2] = c[2];
          pixels[i + 3] = 255;
        }
      }
      return pixels;
    }

    test('açık gri zemindeki kırmızı tişört', () {
      final photo = fakePhoto(40, [240, 240, 240], [198, 40, 40]);
      expect(ColorExtractor.dominantPreset(photo, 40, 40)!.name, 'Kırmızı');
    });

    test('arka plan büyük olsa bile kıyafetin rengi bulunur', () {
      // Emülatör kamerasında gördüğümüz hata: açık yeşil-beyaz zemin, ortası
      // kıyafetten büyük olduğu için eskiden "Beyaz" algılanıyordu.
      final photo = fakePhoto(
        40,
        [217, 247, 180],
        [54, 149, 55],
        from: 0.35,
        to: 0.65,
      );
      expect(ColorExtractor.dominantPreset(photo, 40, 40)!.name, 'Yeşil');
    });

    test('beyaz zemindeki beyaz tişört beyaz algılanır', () {
      final photo = fakePhoto(40, [255, 255, 255], [250, 250, 250]);
      expect(ColorExtractor.dominantPreset(photo, 40, 40)!.name, 'Beyaz');
    });

    test('bej zemindeki lacivert kıyafet', () {
      final photo = fakePhoto(40, [210, 180, 140], [26, 35, 126]);
      expect(ColorExtractor.dominantPreset(photo, 40, 40)!.name, 'Lacivert');
    });
  });

  group('Türkçe arama', () {
    test('büyük I ve İ harfleri doğru küçültülür', () {
      expect(normalizeForSearch('IŞIK'), 'ışık');
      expect(normalizeForSearch('İPEK GÖMLEK'), 'ipek gömlek');
      expect(
        normalizeForSearch('Işıklı Ceket').contains(normalizeForSearch('IŞIK')),
        isTrue,
      );
    });
  });
}
