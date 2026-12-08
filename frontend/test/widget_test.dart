// Smoke test: the app builds without crashing.
import 'package:flutter_test/flutter_test.dart';

import 'package:jilin_trip_frontend/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const JilinTripApp());
    // Just verifies the widget tree builds; no interaction needed yet.
    expect(find.byType(JilinTripApp), findsOneWidget);
  });
}
