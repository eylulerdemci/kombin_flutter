import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/app_data_store.dart';
import '../models/clothing_colors.dart';
import '../models/clothing_item.dart';
import '../services/color_extractor.dart';
import '../services/image_storage.dart';

/// Kıyafet ekleme ve düzenleme formu (alttan açılan sayfa).
/// [existing] verilirse düzenleme modunda açılır.
class ClothingFormSheet extends StatefulWidget {
  final ClothingItem? existing;

  const ClothingFormSheet({super.key, this.existing});

  /// Formu açar. Kayıt başarılıysa kullanıcıya bilgi mesajı gösterir.
  static Future<void> show(
    BuildContext context, {
    ClothingItem? existing,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final savedName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ClothingFormSheet(existing: existing),
    );
    if (savedName == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? '"$savedName" dolaba eklendi!'
              : '"$savedName" güncellendi!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  State<ClothingFormSheet> createState() => _ClothingFormSheetState();
}

class _ClothingFormSheetState extends State<ClothingFormSheet> {
  final _store = AppDataStore();
  final _picker = ImagePicker();
  late final TextEditingController _nameController;
  final _colorScrollController = ScrollController();

  // Renk listesindeki her öğenin genişliği ve aralarındaki boşluk.
  static const double _colorItemWidth = 56;
  static const double _colorItemGap = 12;

  late ClothingCategory _category;
  late Color _color;
  late List<PresetColor> _colorOptions;

  /// Kayıtlı fotoğrafın adı ya da yeni seçilen fotoğrafın geçici yolu.
  String? _imagePath;
  String? _detectedColorName;
  String? _error;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _category = existing?.category ?? ClothingCategory.ust;
    _color = existing?.color ?? presetColors.first.color;
    _imagePath = existing?.imagePath;

    // Eski kayıtlarda hazır listede olmayan bir renk olabilir; onu da seçenek yap.
    _colorOptions = [...presetColors];
    final inList = _colorOptions.any(
      (p) => p.color.toARGB32() == _color.toARGB32(),
    );
    if (!inList) _colorOptions.insert(0, PresetColor('Kayıtlı Renk', _color));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _colorScrollController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (image == null || !mounted) return;
      setState(() {
        _imagePath = image.path;
        _error = null;
      });

      // Fotoğraftan rengi otomatik bul ve seçili rengi güncelle.
      final detected = await ColorExtractor.fromFile(image.path);
      if (detected == null || !mounted) return;
      setState(() {
        _color = detected.color;
        _detectedColorName = detected.name;
      });
      _scrollToSelectedColor();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = source == ImageSource.camera
            ? 'Kamera açılamadı. Kamera iznini kontrol edin.'
            : 'Fotoğraf seçilemedi. Galeri iznini kontrol edin.';
      });
    }
  }

  /// Algılanan renk listede görünmüyorsa liste o renge kaydırılır.
  void _scrollToSelectedColor() {
    final index = _colorOptions.indexWhere(
      (p) => p.color.toARGB32() == _color.toARGB32(),
    );
    if (index < 0 || !_colorScrollController.hasClients) return;
    final position = _colorScrollController.position;
    final target =
        (index * (_colorItemWidth + _colorItemGap) -
                position.viewportDimension / 2 +
                _colorItemWidth / 2)
            .clamp(0.0, position.maxScrollExtent);
    _colorScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Lütfen geçerli bir kıyafet adı girin.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final existing = widget.existing;
    final draft = ClothingItem(
      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      category: _category,
      color: _color,
      imagePath: _imagePath,
    );

    try {
      if (existing == null) {
        await _store.addClothingItem(draft);
      } else {
        await _store.updateClothingItem(existing, draft);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Kıyafet kaydedilemedi, lütfen tekrar deneyin.';
      });
      return;
    }

    if (mounted) Navigator.pop(context, name);
  }

  /// Ekranda gösterilecek görsel: yeni seçildiyse geçici dosya,
  /// değilse kayıtlı fotoğraf ya da katalog görseli.
  ImageProvider? get _previewImage {
    final path = _imagePath;
    if (path == null || path.isEmpty) return null;
    if (path != widget.existing?.imagePath) return FileImage(File(path));
    return ImageStorage.provider(path);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isEditing ? 'Kıyafeti Düzenle ✏️' : 'Yeni Kıyafet Ekle 👕',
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
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Kıyafet Adı',
                hintText: 'örn. Mavi Keten Gömlek',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.edit),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            const _SectionTitle('Fotoğraf (İsteğe Bağlı)'),
            const SizedBox(height: 8),
            _buildPhotoArea(theme),
            const SizedBox(height: 20),
            const _SectionTitle('Kategori'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ClothingCategory.values.map((cat) {
                final selected = _category == cat;
                return ChoiceChip(
                  avatar: Icon(
                    cat.icon,
                    size: 16,
                    color: selected ? Colors.white : Colors.grey.shade700,
                  ),
                  label: Text(cat.displayName),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: theme.colorScheme.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.grey.shade800,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const _SectionTitle('Renk'),
            if (_detectedColorName != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Fotoğraftan algılandı: $_detectedColorName',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            _buildColorPicker(theme),
            const SizedBox(height: 24),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            SizedBox(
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
                        _isEditing ? 'Değişiklikleri Kaydet' : 'Dolaba Ekle',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoArea(ThemeData theme) {
    final image = _previewImage;
    if (image != null) {
      return SizedBox(
        height: 140,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  color: _color.withValues(alpha: 0.12),
                  child: Image(
                    image: image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
                iconSize: 18,
                tooltip: 'Fotoğrafı kaldır',
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => setState(() {
                  _imagePath = null;
                  _detectedColorName = null;
                }),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: _PhotoButton(
            icon: Icons.photo_library_outlined,
            label: 'Galeriden Seç',
            onTap: () => _pickImage(ImageSource.gallery),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PhotoButton(
            icon: Icons.photo_camera_outlined,
            label: 'Fotoğraf Çek',
            onTap: () => _pickImage(ImageSource.camera),
          ),
        ),
      ],
    );
  }

  Widget _buildColorPicker(ThemeData theme) {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        controller: _colorScrollController,
        scrollDirection: Axis.horizontal,
        itemCount: _colorOptions.length,
        separatorBuilder: (_, _) => const SizedBox(width: _colorItemGap),
        itemBuilder: (context, index) {
          final option = _colorOptions[index];
          final selected = option.color.toARGB32() == _color.toARGB32();
          return GestureDetector(
            onTap: () => setState(() {
              _color = option.color;
              _detectedColorName = null;
            }),
            child: SizedBox(
              width: _colorItemWidth,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: option.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? theme.colorScheme.primary
                            : Colors.grey.shade300,
                        width: selected ? 3 : 1,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            Icons.check,
                            size: 18,
                            // Açık renklerde beyaz tik görünmediği için siyah kullanılır.
                            color: option.color.computeLuminance() > 0.5
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PhotoButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.grey.shade600, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
