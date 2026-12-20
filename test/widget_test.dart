import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cine_scope/main.dart';

void main() {
  testWidgets('CineScope app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CineScopeApp());

    expect(find.text('Մուտք գործեք ձեր կինոաշխարհ'), findsOneWidget);
    await tester.tap(find.text('Շարունակել որպես հյուր →'));
    await tester.pumpAndSettle();

    expect(find.text('CineScope 🎬'), findsOneWidget);
    expect(find.text('Հանրաճանաչ ֆիլմեր'), findsOneWidget);

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Inception'), findsOneWidget);
  });
}