import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bildungsprogramm_app/widgets/widgets.dart';

void main() {
  testWidgets('StatCard zeigt Wert und Beschriftung', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 120,
            child: StatCard(
              icon: Icons.school_outlined,
              value: '42',
              label: 'Kurse',
            ),
          ),
        ),
      ),
    );

    expect(find.text('42'), findsOneWidget);
    expect(find.text('Kurse'), findsOneWidget);
  });

  testWidgets('EmptyState zeigt Titel und Nachricht', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.inbox_outlined,
            title: 'Nichts hier',
            message: 'Es gibt noch keine Daten.',
          ),
        ),
      ),
    );

    expect(find.text('Nichts hier'), findsOneWidget);
    expect(find.text('Es gibt noch keine Daten.'), findsOneWidget);
  });
}
