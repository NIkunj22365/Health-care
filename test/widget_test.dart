import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_log_app/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const MealLogApp());
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
