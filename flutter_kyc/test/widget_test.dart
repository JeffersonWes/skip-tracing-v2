// Widget tests for Flutter KYC application
//
// Run with: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_kyc/main.dart';

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that app title is present
    expect(find.text('KYCKART'), findsOneWidget);
    expect(find.text('Skip Tracing Portal'), findsOneWidget);
  });
}
