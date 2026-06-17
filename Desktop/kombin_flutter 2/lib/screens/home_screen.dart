import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';

class HomeScreen extends StatelessWidget {
  final Function(int) onNavigateToTab;

  const HomeScreen({super.key, required this.onNavigateToTab});

  // A list of stylish quotes
  static const List<String> _quotes = [
    "Moda geçicidir, stil kalıcıdır. - Coco Chanel",
    "Giyinmek bir yaşam biçimidir. - Yves Saint Laurent",
    "Kendi tarzınızı yaratın... Benzersiz olsun. - Anna Wintour",
    "Elbise bir tablodur, onu taşıyan kişi ise sanatçı. - Albar Elbaz",
    "Sadelik en yüksek gelişmişlik düzeyidir. - Leonardo da Vinci",
  ];

  String _getRandomQuote() {
    final random = Random(DateTime.now().day); // Same quote all day
    return _quotes[random.nextInt(_quotes.length)];
  }

  @override
  Widget build(BuildContext context) {
    final store = AppDataStore();
    final todayQuote = _getRandomQuote();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Merhaba, Tarz Sahibi! 👋',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bugün ne giymek istersin?',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.person,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              // Quote Card
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.format_quote,
                        color: Theme.of(context).colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          todayQuote,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: Theme.of(context).colorScheme.onSecondaryContainer,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Stats row
              AnimatedBuilder(
                animation: Listenable.merge([store.clothesNotifier, store.outfitsNotifier]),
                builder: (context, _) {
                  final clothesCount = store.clothesNotifier.value.length;
                  final outfitsCount = store.outfitsNotifier.value.length;

                  return Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context,
                          title: 'Kıyafetler',
                          count: '$clothesCount',
                          icon: Icons.checkroom,
                          color: Colors.indigo.shade50,
                          iconColor: Colors.indigo,
                          onTap: () => onNavigateToTab(1),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          title: 'Kombinler',
                          count: '$outfitsCount',
                          icon: Icons.style,
                          color: Colors.amber.shade50,
                          iconColor: Colors.amber.shade800,
                          onTap: () => onNavigateToTab(2),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 30),

              // Daily Recommendation section
              Text(
                'Günün Kombin Önerisi 🌟',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<List<Outfit>>(
                valueListenable: store.outfitsNotifier,
                builder: (context, outfits, _) {
                  if (outfits.isEmpty) {
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            Icon(Icons.style_outlined, size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text(
                              'Henüz bir kombin oluşturmadınız!',
                              style: TextStyle(fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Günün önerisini görmek için Kombinler sekmesine gidip ilk kombinini hemen tasarla.',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => onNavigateToTab(2),
                              icon: const Icon(Icons.add),
                              label: const Text('Kombin Tasarla'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Select a deterministic "combo of the day" based on today's date hash
                  final dayIndex = DateTime.now().day % outfits.length;
                  final recommendedOutfit = outfits[dayIndex];

                  return Card(
                    elevation: 4,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      onTap: () => onNavigateToTab(2),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    recommendedOutfit.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Bugünün Kombini',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Bugün harika görünmek için bu parçaları bir araya getirebilirsin:',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                            const SizedBox(height: 16),
                            // Outfit item badges
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: recommendedOutfit.items.map((item) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    border: Border.all(color: Colors.grey.shade200),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Category icon or Image thumbnail
                                      item.imagePath != null && item.imagePath!.isNotEmpty
                                          ? Container(
                                              width: 14,
                                              height: 14,
                                              decoration: const BoxDecoration(shape: BoxShape.circle),
                                              child: ClipOval(
                                                child: Image.file(
                                                  File(item.imagePath!),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) => Icon(item.category.icon, size: 14, color: Colors.grey.shade700),
                                                ),
                                              ),
                                            )
                                          : Icon(item.category.icon, size: 14, color: Colors.grey.shade700),
                                      const SizedBox(width: 6),
                                      Text(
                                        item.name,
                                        style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                                      ),
                                      const SizedBox(width: 6),
                                      // Color bubble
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
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),

              // Quick Actions header
              Text(
                'Hızlı İşlemler ⚡',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              // Quick action grid
              Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      context,
                      title: 'Dolaba Ekle',
                      subtitle: 'Yeni kıyafet kaydet',
                      icon: Icons.add_to_photos_outlined,
                      onTap: () => onNavigateToTab(1),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionCard(
                      context,
                      title: 'Kombin Yap',
                      subtitle: 'Yeni tarzlar dene',
                      icon: Icons.auto_awesome_outlined,
                      onTap: () => onNavigateToTab(2),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                count,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade900,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
