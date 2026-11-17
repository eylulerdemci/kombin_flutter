import 'package:flutter/material.dart';
import '../data/app_data_store.dart';
import '../models/outfit.dart';
import '../widgets/clothing_chip.dart';
import 'outfit_form_sheet.dart';

class OutfitsScreen extends StatelessWidget {
  const OutfitsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Outfit outfit) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kombini Sil?'),
        content: Text(
          '"${outfit.name}" kombinini silmek istediğinize emin misiniz? '
          'Dolabınızdaki kıyafetler silinmeyecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await AppDataStore().removeOutfit(outfit.id);
      messenger.showSnackBar(const SnackBar(content: Text('Kombin silindi')));
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Kombin silinemedi')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppDataStore();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kombinlerim 🕶️',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => OutfitFormSheet.show(context),
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Kombin Tasarla'),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([store.outfitsNotifier, store.isLoading]),
        builder: (context, _) {
          if (store.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final outfits = store.outfitsNotifier.value;
          if (outfits.isEmpty) return _buildEmptyState();

          return ListView.separated(
            // Alttaki boşluk, son kartın butonun altında kalmaması için.
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            itemCount: outfits.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) =>
                _buildOutfitCard(context, outfits[index]),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.style_outlined, size: 64, color: Colors.grey.shade400),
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
              'Henüz hiçbir kombin tasarlamadınız. "Kombin Tasarla" butonuna basıp '
              '"Bana Kombin Öner" ile hemen başlayabilirsiniz!',
              style: TextStyle(color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutfitCard(BuildContext context, Outfit outfit) {
    final date = outfit.createdDate;
    final dateText =
        '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

    return Card(
      elevation: 3,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        // Karta dokununca düzenleme formu açılır.
        onTap: () => OutfitFormSheet.show(context, existing: outfit),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          outfit.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dateText,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sil',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () => _confirmDelete(context, outfit),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (outfit.items.isEmpty)
                Text(
                  'Bu kombindeki tüm kıyafetler silinmiş. Düzenlemek için dokunun.',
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
                  children: outfit.items
                      .map((item) => ClothingChip(item: item, fontSize: 11))
                      .toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
