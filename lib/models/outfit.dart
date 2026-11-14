import 'clothing_item.dart';

class Outfit {
  final String id;
  final String name;
  final List<ClothingItem> items;
  final DateTime createdDate;

  const Outfit({
    required this.id,
    required this.name,
    required this.items,
    required this.createdDate,
  });
}
