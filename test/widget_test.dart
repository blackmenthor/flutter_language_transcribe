// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_language_transcribe/main.dart';

void main() {
  testWidgets('App loads language selection screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LanguageTranscribeApp());

    // Verify that the language selection screen is shown
    expect(find.text('Choose a Language'), findsOneWidget);
    expect(find.text('Select a language to practice:'), findsOneWidget);
  });
}
