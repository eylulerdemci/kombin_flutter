import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/clothing_colors.dart';

/// Kıyafet fotoğrafındaki baskın rengi bulur.
///
/// Yöntem:
/// 1. Fotoğraf 48 piksel genişliğe küçültülür (hızlı çalışması için).
/// 2. Her piksel en yakın hazır renge (Siyah, Yeşil, Bej...) eşlenir.
///    Böylece aynı rengin açık-koyu tonları tek bir grupta toplanır.
/// 3. Fotoğrafın kenarlarında en çok görülen renk "arka plan" kabul edilir.
/// 4. Fotoğrafın ortasında, arka plan dışında en çok görülen renk seçilir.
///    Ortada arka plan dışında neredeyse hiçbir şey yoksa (örneğin beyaz
///    zeminde beyaz tişört) arka plan rengi sonuç olarak kabul edilir.
class ColorExtractor {
  ColorExtractor._();

  /// Ortadaki arka plan dışı piksellerin oranı bundan azsa kıyafet,
  /// arka planla aynı renkte kabul edilir.
  static const double _minForegroundRatio = 0.05;

  static Future<PresetColor?> fromFile(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 48);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final width = image.width;
      final height = image.height;
      image.dispose();
      if (data == null) return null;

      return dominantPreset(data.buffer.asUint8List(), width, height);
    } catch (e) {
      debugPrint('Renk tespit edilemedi: $e');
      return null;
    }
  }

  /// RGBA piksel dizisinden baskın hazır rengi bulur. Test edilebilmesi için ayrı tutuldu.
  @visibleForTesting
  static PresetColor? dominantPreset(Uint8List rgba, int width, int height) {
    final borderCounts = <PresetColor, int>{};
    final centerCounts = <PresetColor, int>{};

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = (y * width + x) * 4;
        if (i + 3 >= rgba.length || rgba[i + 3] < 128)
          continue; // saydam pikseller atlanır

        final preset = nearestPresetColor(
          Color.fromARGB(255, rgba[i], rgba[i + 1], rgba[i + 2]),
        );

        final isBorder =
            x < width * 0.1 ||
            x >= width * 0.9 ||
            y < height * 0.1 ||
            y >= height * 0.9;
        final isCenter =
            x >= width * 0.15 &&
            x < width * 0.85 &&
            y >= height * 0.15 &&
            y < height * 0.85;

        if (isBorder) borderCounts[preset] = (borderCounts[preset] ?? 0) + 1;
        if (isCenter) centerCounts[preset] = (centerCounts[preset] ?? 0) + 1;
      }
    }

    if (centerCounts.isEmpty) return null;

    final background = _mostFrequent(borderCounts);
    final foreground = Map.of(centerCounts)..remove(background);

    final total = centerCounts.values.fold(0, (a, b) => a + b);
    final foregroundTotal = foreground.values.fold(0, (a, b) => a + b);

    if (foregroundTotal < total * _minForegroundRatio) {
      return _mostFrequent(centerCounts);
    }
    return _mostFrequent(foreground);
  }

  static PresetColor? _mostFrequent(Map<PresetColor, int> counts) {
    if (counts.isEmpty) return null;
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }
}
