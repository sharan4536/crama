// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:crama/main.dart';

void main() {
  testWidgets('CramaApp renders initial dashboard route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CramaApp());
    await tester.pumpAndSettle();

    expect(find.text('TOTAL COLLECTED'), findsOneWidget);
    expect(find.text('\$7,150.00'), findsOneWidget);
  });
}
