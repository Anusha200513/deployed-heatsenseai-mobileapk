// HeatSense AI - Widget Tests
//
// Basic widget tests for the HeatSense AI application.
// These tests verify core UI functionality and app initialization.

import 'package:flutter_test/flutter_test.dart';
import 'package:heatwavemobileapp/main.dart';

void main() {
  testWidgets('HeatSense AI app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Note: This test may need mocking of Supabase and other services
    // for full functionality testing.
    await tester.pumpWidget(const HeatSenseApp());

    // Allow the widget tree to settle
    await tester.pump();

    // Verify that the app launches without errors
    // The MaterialApp should be present
    expect(find.byType(HeatSenseApp), findsOneWidget);
  });
}
