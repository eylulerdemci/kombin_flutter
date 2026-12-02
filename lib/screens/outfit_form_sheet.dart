import 'package:flutter/material.dart';
import '../data/app_data_store.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';
import '../services/outfit_suggester.dart';
import '../theme/app_theme.dart';
import '../widgets/outfit_card.dart';

/// Kombin oluşturma ve düzenleme formu.
/// [existing] verilirse düzenleme modunda açılır.
class OutfitFormSheet extends StatefulWidget {
  final Outfit? existing;

  const OutfitFormSheet({super.key, this.existing});

  static Future<void> show(BuildContext context, {Outfit? existing}) async {
    final messenger = ScaffoldMessenger.of(context);
    final savedName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => OutfitFormSheet(existing: existing),
    );
    if (savedName == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? '"$savedName" kombini kaydedildi!'
              : '"$savedName" kombini güncellendi!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  State<OutfitFormSheet> createState() => _OutfitFormSheetState();
}

class _OutfitFormSheetState extends State<OutfitFormSheet> {
  final _store = AppDataStore();
  final _suggester = OutfitSuggester();
  late final TextEditingController _nameController;
  final Map<ClothingCategory, ClothingItem> _selected = {};

  String? _error;
  String? _info;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    for (final item in widget.existing?.items ?? const <ClothingItem>[]) {
      _selected.putIfAbsent(item.category, () => item);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _suggest() {
    final result = _suggester.suggest(_store.clothesNotifier.value);
    setState(() {
      if (result.isSuccess) {
        _selected
          ..clear()
          ..addAll(result.items!);
        if (_nameController.text.trim().isEmpty) {
          _nameController.text = 'Önerilen Kombin';
        }
        _error = null;
        _info =
            'Renk uyumuna göre seçildi. İstediğin parçayı değiştirebilirsin.';
      } else {
        _info = null;
        _error = result.message;
      }
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Lütfen kombine bir isim verin.');
      return;
    }
    if (_selected.isEmpty) {
      setState(() => _error = 'Lütfen kombin için en az bir kıyafet seçin.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    // Parçalar her zaman kategori sırasıyla kaydedilir (üst, alt, ayakkabı...).
    final items = ClothingCategory.values
        .where(_selected.containsKey)
        .map((c) => _selected[c]!)
        .toList();
    final existing = widget.existing;

    try {
      if (existing == null) {
        await _store.addOutfit(
          Outfit(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: name,
            items: items,
            createdDate: DateTime.now(),
          ),
        );
      } else {
        await _store.updateOutfit(
          Outfit(
            id: existing.id,
            name: name,
            items: items,
            createdDate: existing.createdDate,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Kombin kaydedilemedi, lütfen tekrar deneyin.';
      });
      return;
    }

    if (mounted) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? 'Kombini Düzenle ✏️' : 'Kombin Tasarla ✨',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _suggest,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Bana Kombin Öner'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    if (_info != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _info!,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    HarmonyBadge(
                      items: _selected.values.toList(),
                      expanded: true,
                    ),
                    const SizedBox(height: 8),
                    ...ClothingCategory.values.map((category) {
                      final items = clothes
                          .where((c) => c.category == category)
                          .toList();
                      return _buildCategorySelector(theme, category, items);
                    }),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20, top: 10),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEditing
                                ? 'Değişiklikleri Kaydet'
                                : 'Kombini Kaydet',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategorySelector(
    ThemeData theme,
    ClothingCategory category,
    List<ClothingItem> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(category.icon, size: 18, color: theme.colorScheme.primary),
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
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16, left: 26),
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
            height: 66,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = _selected[category]?.id == item.id;
                return GestureDetector(
                  onTap: () => setState(() {
                    _info = null;
                    if (isSelected) {
                      _selected.remove(category);
                    } else {
                      _selected[category] = item;
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 168,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primarySoft
                          : AppColors.surface,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClothingTile(item: item, size: 44),
                        const SizedBox(width: 8),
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
                            color: theme.colorScheme.primary,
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
  }
}
