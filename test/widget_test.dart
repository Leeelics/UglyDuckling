// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ugly_duckling/main.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const UglyDucklingApp());

    // Verify that our app loads with initial state
    expect(find.text('🦢 Ugly Duckling'), findsOneWidget);
    expect(find.text('通过微小的积累，从丑小鸭变成白天鹅'), findsOneWidget);
    expect(find.text('开始练习天鹅臂'), findsOneWidget);
  });
}
