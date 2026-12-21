import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/routing/app_router.dart';
import 'package:crama/main.dart';
import 'package:crama/core/data/business_models.dart';

void main() {
  test(
    'request IDs have browser-safe entropy and valid record identifiers',
    () {
      final ids = List.generate(100, (_) => newRequestId());
      expect(ids.toSet(), hasLength(100));
      for (final id in ids) {
        expect(RegExp(r'^\d+-[a-f0-9]{32}$').hasMatch(id), isTrue);
      }
    },
  );
  for (final width in [390.0, 1280.0]) {
    testWidgets('Add Customer shortcut opens and saves at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = DemoBusinessRepository(seed: false);
      appRouter.go('/customers');
      await tester.pumpWidget(CramaApp(repository: repository));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AI'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add Customer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Customer'));
      await tester.pumpAndSettle();
      expect(find.text('CRAMA Intelligence'), findsNothing);
      expect(find.byKey(const Key('customer-name')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('customer-name')),
        'Shortcut Customer',
      );
      await tester.tap(find.text('Save customer'));
      await tester.pumpAndSettle();
      expect(repository.customers.single.name, 'Shortcut Customer');
      expect(find.text('Shortcut Customer'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      repository.dispose();
    });
    testWidgets('Add customer from directory at $width', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = DemoBusinessRepository(seed: false);
      appRouter.go('/customers');
      await tester.pumpWidget(CramaApp(repository: repository));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New customer'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('customer-name')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('customer-name')),
        'Directory Customer',
      );
      await tester.tap(find.text('Save customer'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Directory Customer'), findsOneWidget);
      expect(repository.customers.single.name, 'Directory Customer');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      repository.dispose();
    });
  }
}
