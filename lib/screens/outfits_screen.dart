import 'package:flutter/material.dart';
import '../data/app_data_store.dart';
import '../models/outfit.dart';
import '../theme/app_theme.dart';
import '../widgets/outfit_card.dart';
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
      appBar: AppBar(title: const Text('Kombinlerim')),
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
            separatorBuilder: (_, _) => const SizedBox(height: 12),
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
          children: const [
            Icon(Icons.style_outlined, size: 64, color: AppColors.border),
            SizedBox(height: 16),
            Text(
              'Kayıtlı Kombin Yok',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Henüz hiçbir kombin tasarlamadınız. "Kombin Tasarla" butonuna basıp '
              '"Bana Kombin Öner" ile hemen başlayabilirsiniz!',
              style: TextStyle(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutfitCard(BuildContext context, Outfit outfit) {
    return OutfitCard(
      outfit: outfit,
      onTap: () => OutfitFormSheet.show(context, existing: outfit),
      onDelete: () => _confirmDelete(context, outfit),
    );
  }
}
