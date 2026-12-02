import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Kıyafet fotoğraflarını uygulamanın kalıcı klasöründe saklar.
///
/// Neden gerekli: image_picker'ın verdiği dosya geçici (cache) klasördedir ve
/// işletim sistemi bu klasörü istediği zaman temizleyebilir. Ayrıca iOS'ta
/// uygulama klasörünün tam yolu güncellemelerden sonra değişebilir. Bu yüzden
/// fotoğrafı kalıcı klasöre kopyalıyor, veritabanına sadece dosya adını yazıyoruz.
class ImageStorage {
  ImageStorage._();

  static const _folderName = 'clothing_images';

  /// Uygulamayla gelen katalog görselleri veritabanında bu önekle saklanır,
  /// örneğin "asset:k01.jpg" → assets/photos/k01.jpg
  static const assetPrefix = 'asset:';
  static const _assetFolder = 'assets/photos/';

  static bool isAsset(String? stored) =>
      stored != null && stored.startsWith(assetPrefix);
  static Directory? _imagesDir;

  /// main() içinde uygulama başlamadan önce bir kez çağrılır.
  static Future<void> init() async {
    if (kIsWeb) return;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, _folderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _imagesDir = dir;
  }

  /// Seçilen fotoğrafı kalıcı klasöre kopyalar ve kaydedilecek dosya adını döner.
  static Future<String> save(String pickedPath, String itemId) async {
    final dir = _imagesDir;
    if (dir == null) return pickedPath;
    // Dosya adı her seferinde farklı olur; aynı adla üzerine yazılsaydı
    // Flutter eski fotoğrafı önbellekten göstermeye devam ederdi.
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${itemId}_$stamp${p.extension(pickedPath)}';
    await File(pickedPath).copy(p.join(dir.path, fileName));
    return fileName;
  }

  /// Veritabanındaki değeri ekranda gösterilecek dosyaya çevirir.
  /// Eski kayıtlardaki tam yollar da desteklenir.
  static File? resolve(String? stored) {
    if (stored == null || stored.isEmpty || isAsset(stored)) return null;
    if (p.isAbsolute(stored)) return File(stored);
    final dir = _imagesDir;
    if (dir == null) return null;
    return File(p.join(dir.path, stored));
  }

  /// Kayıtlı görseli ekranda gösterilecek resim kaynağına çevirir:
  /// katalog görseli ise uygulama içinden, değilse dosyadan okunur.
  static ImageProvider? provider(String? stored) {
    if (isAsset(stored)) {
      return AssetImage(
        '$_assetFolder${stored!.substring(assetPrefix.length)}',
      );
    }
    final file = resolve(stored);
    return file == null ? null : FileImage(file);
  }

  /// Kıyafet silinince fotoğrafını da diskten siler.
  static Future<void> delete(String? stored) async {
    final file = resolve(stored);
    if (file == null) return;
    // Sadece uygulamanın kendi klasöründeki dosyalar silinir.
    if (_imagesDir == null || !p.isWithin(_imagesDir!.path, file.path)) return;
    try {
      if (await file.exists()) await file.delete();
    } catch (e) {
      debugPrint('Fotoğraf silinemedi: $e');
    }
  }
}
