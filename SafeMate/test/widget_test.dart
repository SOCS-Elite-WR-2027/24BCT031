// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safemate/app.dart';

void main() {
  testWidgets('SafeMate splash renders', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_done': false});
    await tester.pumpWidget(const SafeMateApp());
    expect(find.text('SafeMate'), findsOneWidget);
    expect(find.byIcon(Icons.shield_rounded), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Skip'), findsOneWidget);
  });
}
