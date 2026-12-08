// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bildungsprogramm_app/main.dart';

void main() {
  testWidgets('Grüßtext prüfen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BildungsprogrammApp());

    // Verify that der Willkommens-Text angezeigt wird.
    expect(find.text('Willkommen beim Bildungsprogramm!'), findsOneWidget);
  });
}
