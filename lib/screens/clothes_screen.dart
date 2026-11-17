import 'package:flutter/material.dart';
import '../data/app_data_store.dart';
import '../models/clothing_item.dart';
import '../utils/text_utils.dart';
import '../widgets/clothing_chip.dart';
import 'clothing_form_sheet.dart';

class ClothesScreen extends StatefulWidget {
  const ClothesScreen({super.key});

  @override
  State<ClothesScreen> createState() => _ClothesScreenState();
}

class _ClothesScreenState extends State<ClothesScreen> {
  final AppDataStore _store = AppDataStore();
  final _searchController = TextEditingController();
  ClothingCategory? _selectedFilter;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ClothingItem> _applyFilters(List<ClothingItem> clothes) {
    final query = normalizeForSearch(_query);
    return clothes.where((item) {
      if (_selectedFilter != null && item.category != _selectedFilter)
        return false;
      if (query.isEmpty) return true;
      return normalizeForSearch(item.name).contains(query);
    }).toList();
  }

  Future<void> _confirmDelete(ClothingItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kıyafeti Sil?'),
        content: Text(
          '"${item.name}" adlı kıyafeti dolabınızdan silmek istediğinize emin misiniz? '
          'Bu kıyafet içinde bulunduğu kombinlerden de çıkarılacak.',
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
      await _store.removeClothingItem(item);
      messenger.showSnackBar(const SnackBar(content: Text('Kıyafet silindi')));
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Kıyafet silinemedi')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kıyafet Dolabım 👗',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Kıyafet ara...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Aramayı temizle',
                        onPressed: () => setState(() {
                          _searchController.clear();
                          _query = '';
                        }),
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ClothingFormSheet.show(context),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Ekle'),
      ),
      body: Column(
        children: [
          _buildCategoryFilters(),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                _store.clothesNotifier,
                _store.isLoading,
              ]),
              builder: (context, _) {
                if (_store.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                final filtered = _applyFilters(_store.clothesNotifier.value);
                if (filtered.isEmpty) return _buildEmptyState();

                return GridView.builder(
                  // Alttaki boşluk, son satırın "Yeni Ekle" butonunun altında kalmaması için.
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      _buildClothingCard(filtered[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          FilterChip(
            label: const Text('Tümü'),
            selected: _selectedFilter == null,
            onSelected: (_) => setState(() => _selectedFilter = null),
          ),
          ...ClothingCategory.values.map((cat) {
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: FilterChip(
                label: Text(cat.displayName),
                selected: _selectedFilter == cat,
                onSelected: (selected) =>
                    setState(() => _selectedFilter = selected ? cat : null),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final String message;
    if (_query.isNotEmpty) {
      message = '"$_query" ile eşleşen kıyafet yok.';
    } else if (_selectedFilter != null) {
      message = 'Bu kategoride henüz bir kıyafet eklemediniz.';
    } else {
      message = 'Dolabınız şu an boş. Yeni kıyafet ekleyerek başlayın!';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _query.isNotEmpty
                  ? Icons.search_off
                  : (_selectedFilter?.icon ?? Icons.inventory_2_outlined),
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Kıyafet Bulunamadı',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClothingCard(ClothingItem item) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        // Karta dokununca düzenleme formu açılır.
        onTap: () => ClothingFormSheet.show(context, existing: item),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: item.color.withValues(alpha: 0.08),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClothingImage(
                        item: item,
                        iconSize: 44,
                        iconColor: item.isLightColor
                            ? Colors.grey.shade600
                            : item.color.withValues(alpha: 0.8),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: item.color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        tooltip: 'Sil',
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => _confirmDelete(item),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.category.displayName,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
