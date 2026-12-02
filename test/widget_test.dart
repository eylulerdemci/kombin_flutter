import 'package:flutter_test/flutter_test.dart';
import 'package:kombin_flutter/main.dart';

void main() {
  testWidgets('Uygulama açılır, ana sayfa ve alt menü görünür', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KombinApp());

    expect(find.text('Bugün ne giymek istersin?'), findsOneWidget);
    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text('Kıyafetler'), findsOneWidget);
    expect(find.text('Kombinler'), findsOneWidget);
  });
}
