import 'package:flutter/material.dart';

/// Kıyafet eklerken seçilebilen hazır renkler.
class PresetColor {
  final String name;
  final Color color;

  const PresetColor(this.name, this.color);
}

const List<PresetColor> presetColors = [
  PresetColor('Siyah', Color(0xFF000000)),
  PresetColor('Beyaz', Color(0xFFFFFFFF)),
  PresetColor('Gri', Color(0xFF757575)),
  PresetColor('Lacivert', Color(0xFF1A237E)),
  PresetColor('Mavi', Color(0xFF1565C0)),
  PresetColor('Açık Mavi', Color(0xFF64B5F6)),
  PresetColor('Bej', Color(0xFFD2B48C)),
  PresetColor('Kahverengi', Color(0xFF795548)),
  PresetColor('Kırmızı', Color(0xFFC62828)),
  PresetColor('Pembe', Color(0xFFEC407A)),
  PresetColor('Yeşil', Color(0xFF2E7D32)),
  PresetColor('Haki', Color(0xFF827717)),
  PresetColor('Hardal', Color(0xFFFFA000)),
  PresetColor('Mor', Color(0xFF6A1B9A)),
];

/// Verilen renge en yakın hazır rengi bulur.
///
/// Uzaklık "redmean" formülüyle hesaplanır: düz RGB farkına göre insan
/// gözünün renk algısına daha yakın sonuç verir (göz yeşile daha duyarlıdır,
/// kırmızı ve mavinin ağırlığı rengin kırmızılığına göre değişir).
PresetColor nearestPresetColor(Color color) {
  PresetColor best = presetColors.first;
  double bestDistance = double.infinity;
  for (final preset in presetColors) {
    final distance = _colorDistance(preset.color, color);
    if (distance < bestDistance) {
      bestDistance = distance;
      best = preset;
    }
  }
  return best;
}

double _colorDistance(Color a, Color b) {
  final r1 = a.r * 255, g1 = a.g * 255, b1 = a.b * 255;
  final r2 = b.r * 255, g2 = b.g * 255, b2 = b.b * 255;
  final redMean = (r1 + r2) / 2;
  final dr = r1 - r2, dg = g1 - g2, db = b1 - b2;
  return (2 + redMean / 256) * dr * dr +
      4 * dg * dg +
      (2 + (255 - redMean) / 256) * db * db;
}

/// Siyah, beyaz, gri, bej, kahverengi, lacivert ve koyu kot mavisi gibi
/// her şeyle uyan "nötr" renkleri tespit eder.
bool isNeutralColor(Color color) {
  final hsl = HSLColor.fromColor(color);
  final h = hsl.hue;
  final s = hsl.saturation;
  final l = hsl.lightness;

  if (s < 0.25 || l < 0.15 || l > 0.9) return true; // siyah, beyaz, gri tonları
  if (h >= 10 && h <= 45 && s < 0.6) return true; // bej, kahverengi, krem
  if (h >= 200 && h <= 240 && l < 0.45) return true; // lacivert, koyu kot
  return false;
}

/// İki rengin ne kadar uyumlu olduğunu puanlar.
/// Pozitif: uyumlu, negatif: uyumsuz.
int colorHarmonyScore(Color a, Color b) {
  final aNeutral = isNeutralColor(a);
  final bNeutral = isNeutralColor(b);
  if (aNeutral && bNeutral) return 1;
  if (aNeutral || bNeutral) return 2; // nötr + renkli her zaman iyi durur

  final diff = (HSLColor.fromColor(a).hue - HSLColor.fromColor(b).hue).abs();
  final hueDistance = diff > 180 ? 360 - diff : diff;

  if (hueDistance <= 30) return 2; // benzer tonlar (ton sür ton)
  if (hueDistance >= 150) return 1; // tamamlayıcı renkler
  return -2; // birbiriyle çatışan iki canlı renk
}
