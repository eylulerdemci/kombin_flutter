import 'package:flutter/material.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';
import 'database_helper.dart';

class AppDataStore {
  // Singleton instance
  static final AppDataStore _instance = AppDataStore._internal();
  factory AppDataStore() => _instance;
  AppDataStore._internal() {
    _loadFromDatabase();
  }

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Notifiers (keeps existing UI reactive!)
  final ValueNotifier<List<ClothingItem>> clothesNotifier = ValueNotifier<List<ClothingItem>>([]);
  final ValueNotifier<List<Outfit>> outfitsNotifier = ValueNotifier<List<Outfit>>([]);

  Future<void> _loadFromDatabase() async {
    try {
      final dbClothesCount = await _dbHelper.getClothesCount();
      if (dbClothesCount == 0) {
        // Seed default items
        await _seedInitialData();
      }

      // Load all clothes from SQLite
      final dbClothes = await _dbHelper.getClothes();
      clothesNotifier.value = dbClothes;

      // Load all outfits from SQLite
      final dbOutfits = await _dbHelper.getOutfits(dbClothes);
      outfitsNotifier.value = dbOutfits;
    } catch (e) {
      debugPrint("Error loading data from SQLite: $e");
    }
  }

  Future<void> _seedInitialData() async {
    final initialClothes = [
      ClothingItem(
        id: '1',
        name: 'Siyah Basic Tişört',
        category: ClothingCategory.ust,
        color: Colors.black,
      ),
      ClothingItem(
        id: '2',
        name: 'Beyaz Keten Gömlek',
        category: ClothingCategory.ust,
        color: Colors.white,
      ),
      ClothingItem(
        id: '3',
        name: 'Mavi Slim Fit Jean',
        category: ClothingCategory.alt,
        color: Colors.blue.shade800,
      ),
      ClothingItem(
        id: '4',
        name: 'Bej Kargo Pantolon',
        category: ClothingCategory.alt,
        color: const Color(0xFFD2B48C),
      ),
      ClothingItem(
        id: '5',
        name: 'Beyaz Spor Ayakkabı',
        category: ClothingCategory.ayakkabi,
        color: Colors.white,
      ),
      ClothingItem(
        id: '6',
        name: 'Kahverengi Deri Bot',
        category: ClothingCategory.ayakkabi,
        color: Colors.brown,
      ),
      ClothingItem(
        id: '7',
        name: 'Mavi Kot Ceket',
        category: ClothingCategory.disGiyim,
        color: Colors.blue.shade300,
      ),
      ClothingItem(
        id: '8',
        name: 'Siyah Deri Mont',
        category: ClothingCategory.disGiyim,
        color: Colors.black,
      ),
      ClothingItem(
        id: '9',
        name: 'Gümüş Kol Saati',
        category: ClothingCategory.aksesuar,
        color: Colors.grey,
      ),
      ClothingItem(
        id: '10',
        name: 'Siyah Güneş Gözlüğü',
        category: ClothingCategory.aksesuar,
        color: Colors.black,
      ),
    ];

    for (final item in initialClothes) {
      await _dbHelper.insertClothingItem(item);
    }

    final initialOutfits = [
      Outfit(
        id: '101',
        name: 'Günlük Rahat Kombin',
        items: [
          initialClothes[0],
          initialClothes[2],
          initialClothes[4],
          initialClothes[6],
          initialClothes[9],
        ],
        createdDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Outfit(
        id: '102',
        name: 'Şık Yaz Akşamı',
        items: [
          initialClothes[1],
          initialClothes[3],
          initialClothes[4],
          initialClothes[8],
        ],
        createdDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    for (final outfit in initialOutfits) {
      await _dbHelper.insertOutfit(outfit);
    }
  }

  // Actions
  Future<void> addClothingItem(ClothingItem item) async {
    await _dbHelper.insertClothingItem(item);
    // Refresh memory cache to emit live updates
    final dbClothes = await _dbHelper.getClothes();
    clothesNotifier.value = dbClothes;
  }

  Future<void> removeClothingItem(String id) async {
    await _dbHelper.deleteClothingItem(id);
    // Refresh memory cache
    final dbClothes = await _dbHelper.getClothes();
    clothesNotifier.value = dbClothes;

    // Refresh outfits too, since cascading deletes in DB
    // might have modified items inside outfits
    final dbOutfits = await _dbHelper.getOutfits(dbClothes);
    outfitsNotifier.value = dbOutfits;
  }

  Future<void> addOutfit(Outfit outfit) async {
    await _dbHelper.insertOutfit(outfit);
    // Refresh memory cache
    final dbOutfits = await _dbHelper.getOutfits(clothesNotifier.value);
    outfitsNotifier.value = dbOutfits;
  }

  Future<void> removeOutfit(String id) async {
    await _dbHelper.deleteOutfit(id);
    // Refresh memory cache
    final dbOutfits = await _dbHelper.getOutfits(clothesNotifier.value);
    outfitsNotifier.value = dbOutfits;
  }
}
