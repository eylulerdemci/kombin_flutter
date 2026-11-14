import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kombin_flutter/main.dart';

void main() {
  testWidgets('Kombin Planlayici smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const KombinApp());

    // Verify that the welcoming header exists.
    expect(find.textContaining('Merhaba, Tarz Sahibi!'), findsOneWidget);
    
    // Verify that bottom navigation icons exist.
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.checkroom_outlined), findsWidgets);
    expect(find.byIcon(Icons.style_outlined), findsWidgets);
  });
}
