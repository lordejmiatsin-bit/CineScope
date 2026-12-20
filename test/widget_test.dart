import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cine_scope/main.dart';

void main() {
  testWidgets('CineScope login screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CineScopeApp());

    expect(find.text('Մուտք գործել'), findsOneWidget);
    expect(find.text('Շարունակել որպես հյուր'), findsOneWidget);
  });
}
