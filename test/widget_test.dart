import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cine_scope/main.dart';

void main() {
  testWidgets('CineScope app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CineScopeApp());

    // Verify that our main title/header is present.
    expect(find.text('CineScope 🎬'), findsOneWidget);
    expect(find.text('Հանրաճանաչ ֆիլմեր'), findsOneWidget);

    // Verify that search field and initial movies are loaded.
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Inception'), findsOneWidget);
  });
}