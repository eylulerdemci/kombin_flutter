import 'dart:io';
import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';

class OutfitsScreen extends StatefulWidget {
  const OutfitsScreen({super.key});

  @override
  State<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends State<OutfitsScreen> {
  final AppDataStore _store = AppDataStore();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showCreateOutfitSheet() {
    _nameController.clear();
    final Map<ClothingCategory, ClothingItem?> selectedItems = {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final clothes = _store.clothesNotifier.value;

            return DraggableScrollableSheet(
              initialChildSize: 0.9,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Handle bar
                      const SizedBox(height: 12),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kombin Tasarla ✨',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Scrollable content
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: [
                            // Outfit Name Input
                            TextField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                labelText: 'Kombin Adı',
                                hintText: 'örn. Pazar Kahvaltısı Kombini',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.style),
                              ),
                              textCapitalization: TextCapitalization.sentences,
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Parçaları Seçin',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Her kategoriden bir parça seçerek kombininizi oluşturun:',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Categories selectors
                            ...ClothingCategory.values.map((category) {
                              final categoryItems = clothes
                                  .where((item) => item.category == category)
                                  .toList();

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: Row(
                                      children: [
                                        Icon(category.icon, size: 18, color: Theme.of(context).colorScheme.primary),
                                        const SizedBox(width: 8),
                                        Text(
                                          category.displayName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (categoryItems.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 16.0, left: 26),
                                      child: Text(
                                        'Bu kategoride kıyafet yok. Lütfen dolabınıza ekleyin.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade500,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    )
                                  else
                                    SizedBox(
                                      height: 85,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: categoryItems.length,
                                        separatorBuilder: (context, index) => const SizedBox(width: 12),
                                        itemBuilder: (context, index) {
                                          final item = categoryItems[index];
                                          final isSelected = selectedItems[category]?.id == item.id;

                                          return GestureDetector(
                                            onTap: () {
                                              setSheetState(() {
                                                if (isSelected) {
                                                  selectedItems[category] = null;
                                                } else {
                                                  selectedItems[category] = item;
                                                }
                                              });
                                            },
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 200),
                                              width: 140,
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4)
                                                    : Colors.grey.shade50,
                                                border: Border.all(
                                                  color: isSelected
                                                      ? Theme.of(context).colorScheme.primary
                                                      : Colors.grey.shade200,
                                                  width: isSelected ? 2 : 1,
                                                ),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                children: [
                                                  // Color indicator or Image thumbnail
                                                  item.imagePath != null && item.imagePath!.isNotEmpty
                                                      ? Container(
                                                          width: 24,
                                                          height: 24,
                                                          decoration: BoxDecoration(
                                                            shape: BoxShape.circle,
                                                            border: Border.all(color: Colors.grey.shade300, width: 0.5),
                                                          ),
                                                          child: ClipOval(
                                                            child: Image.file(
                                                              File(item.imagePath!),
                                                              fit: BoxFit.cover,
                                                              errorBuilder: (context, error, stackTrace) => Container(color: item.color),
                                                            ),
                                                          ),
                                                        )
                                                      : Container(
                                                          width: 16,
                                                          height: 16,
                                                          decoration: BoxDecoration(
                                                            color: item.color,
                                                            shape: BoxShape.circle,
                                                            border: Border.all(color: Colors.grey.shade300, width: 0.5),
                                                          ),
                                                        ),
                                                  const SizedBox(width: 8),
                                                  // Item name
                                                  Expanded(
                                                    child: Text(
                                                      item.name,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight: isSelected
                                                            ? FontWeight.bold
                                                            : FontWeight.normal,
                                                      ),
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  if (isSelected)
                                                    Icon(
                                                      Icons.check_circle,
                                                      color: Theme.of(context).colorScheme.primary,
                                                      size: 16,
                                                    ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  const Divider(height: 24),
                                ],
                              );
                            }),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                      // Save Button fixed at bottom
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20.0, top: 10),
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              final name = _nameController.text.trim();
                              if (name.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Lütfen kombine bir isim verin.')),
                                );
                                return;
                              }

                              final compiledList = selectedItems.values
                                  .where((item) => item != null)
                                  .cast<ClothingItem>()
                                  .toList();

                              if (compiledList.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Lütfen kombin için en az bir kıyafet seçin.')),
                                );
                                return;
                              }

                              final newOutfit = Outfit(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                name: name,
                                items: compiledList,
                                createdDate: DateTime.now(),
                              );

                              _store.addOutfit(newOutfit);
                              Navigator.pop(context);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('"${newOutfit.name}" kombini başarıyla kaydedildi!'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            child: const Text(
                              'Kombini Kaydet',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kombinlerim 🕶️',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateOutfitSheet,
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Kombin Tasarla'),
      ),
      body: ValueListenableBuilder<List<Outfit>>(
        valueListenable: _store.outfitsNotifier,
        builder: (context, outfitsList, _) {
          if (outfitsList.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.style_outlined,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Kayıtlı Kombin Yok',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Henüz hiçbir kombin tasarlamadınız. Dolabınızdaki kıyafetlerle kombin oluşturmaya hemen başlayın!',
                      style: TextStyle(color: Colors.grey.shade500),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: outfitsList.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final outfit = outfitsList[index];
              return _buildOutfitCard(context, outfit);
            },
          );
        },
      ),
    );
  }

  Widget _buildOutfitCard(BuildContext context, Outfit outfit) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    outfit.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () {
                    // Confirm delete outfit
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Kombini Sil?'),
                        content: Text('"${outfit.name}" kombinini silmek istediğinize emin misiniz? Dolabınızdaki kıyafetler silinmeyecektir.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('İptal'),
                          ),
                          TextButton(
                            onPressed: () {
                              _store.removeOutfit(outfit.id);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Kombin silindi')),
                              );
                            },
                            child: const Text('Sil', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (outfit.items.isEmpty)
              Text(
                'Bu kombindeki tüm kıyafetler silinmiş.',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: outfit.items.map((item) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        item.imagePath != null && item.imagePath!.isNotEmpty
                            ? Container(
                                width: 14,
                                height: 14,
                                decoration: const BoxDecoration(shape: BoxShape.circle),
                                child: ClipOval(
                                  child: Image.file(
                                    File(item.imagePath!),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Icon(item.category.icon, size: 12, color: Colors.grey.shade600),
                                  ),
                                ),
                              )
                            : Icon(item.category.icon, size: 12, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          item.name,
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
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
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
