import 'package:flutter/foundation.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';
import '../services/image_storage.dart';
import 'database_helper.dart';

/// Ekranların kullandığı veri deposu (tekil nesne).
/// Veriyi SQLite'tan okur, değişince ValueNotifier'lar üzerinden ekranları günceller.
class AppDataStore {
  static final AppDataStore _instance = AppDataStore._internal();
  factory AppDataStore() => _instance;
  AppDataStore._internal() {
    _load();
  }

  final DatabaseHelper _db = DatabaseHelper.instance;

  final ValueNotifier<List<ClothingItem>> clothesNotifier = ValueNotifier([]);
  final ValueNotifier<List<Outfit>> outfitsNotifier = ValueNotifier([]);

  /// Veri ilk kez yüklenirken true. Ekranlar bu sırada "boş" mesajı yerine
  /// yükleniyor göstergesi gösterir.
  final ValueNotifier<bool> isLoading = ValueNotifier(true);

  Future<void> _load() async {
    try {
      await _refreshAll();
    } catch (e) {
      debugPrint('Veriler SQLite\'tan yüklenemedi: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _refreshAll() async {
    final clothes = await _db.getClothes();
    clothesNotifier.value = clothes;
    outfitsNotifier.value = await _db.getOutfits(clothes);
  }

  Future<void> _refreshOutfits() async {
    outfitsNotifier.value = await _db.getOutfits(clothesNotifier.value);
  }

  /// Yeni kıyafeti kaydeder. Fotoğraf seçildiyse önce kalıcı klasöre kopyalanır.
  Future<void> addClothingItem(ClothingItem draft) async {
    final toSave = await _storeNewImage(draft);
    await _db.insertClothingItem(toSave);
    clothesNotifier.value = await _db.getClothes();
  }

  /// Var olan kıyafeti günceller.
  /// [draft.imagePath] değeri: eskisiyle aynıysa fotoğraf korunur, null ise
  /// fotoğraf kaldırılır, farklıysa yeni seçilmiş fotoğraftır.
  Future<void> updateClothingItem(
    ClothingItem original,
    ClothingItem draft,
  ) async {
    final imageChanged = draft.imagePath != original.imagePath;
    final toSave = imageChanged ? await _storeNewImage(draft) : draft;
    await _db.updateClothingItem(toSave);
    if (imageChanged) await ImageStorage.delete(original.imagePath);
    // Kombinlerdeki kıyafet bilgisi de (ad, renk) güncellensin.
    await _refreshAll();
  }

  Future<ClothingItem> _storeNewImage(ClothingItem draft) async {
    if (!draft.hasImage) return draft;
    final storedName = await ImageStorage.save(draft.imagePath!, draft.id);
    return draft.copyWith(imagePath: storedName);
  }

  Future<void> removeClothingItem(ClothingItem item) async {
    await _db.deleteClothingItem(item.id);
    await ImageStorage.delete(item.imagePath);
    // Kıyafet silinince içinde bulunduğu kombinler de değişir.
    await _refreshAll();
  }

  Future<void> addOutfit(Outfit outfit) async {
    await _db.insertOutfit(outfit);
    await _refreshOutfits();
  }

  Future<void> updateOutfit(Outfit outfit) async {
    await _db.updateOutfit(outfit);
    await _refreshOutfits();
  }

  Future<void> removeOutfit(String id) async {
    await _db.deleteOutfit(id);
    await _refreshOutfits();
  }
}
