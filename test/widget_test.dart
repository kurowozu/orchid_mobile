import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orchid_mobile/main.dart';

void main() {
  testWidgets('OrchidApp renders DashboardScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const OrchidApp());

    expect(find.text('Orchid AIoT'), findsOneWidget);
    expect(find.text('Live Monitor'), findsOneWidget);
    expect(find.text('Current Temperature'), findsOneWidget);
  });
}
