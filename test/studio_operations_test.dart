import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/data/operations_models.dart';
import 'package:crama/core/theme/crama_theme.dart';
import 'package:crama/features/inventory/presentation/inventory_screen.dart';
import 'package:crama/features/settings/presentation/business_settings_screen.dart';
import 'package:crama/features/analytics/presentation/analytics_screen.dart';

void main() {
  test(
    'quantities use exact thousandths and reports escape spreadsheet formulas',
    () {
      expect(parseQuantity('0.001'), 1);
      expect(parseQuantity('12.125'), 12125);
      expect(parseQuantity('1.0001'), isNull);
      expect(parseQuantity('-1'), isNull);
      expect(formatQuantity(100000), '100');
      expect(formatQuantity(0), '0');
      expect(
        reportCsv([
          ['=SUM(A1)', 'A,"B'],
        ]),
        '"\'=SUM(A1)","A,""B"',
      );
    },
  );
  for (final width in [360.0, 1200.0]) {
    testWidgets(
      'material create, receive, archive guard and stock history at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = DemoBusinessRepository(seed: false);
        await tester.pumpWidget(
          MaterialApp(
            theme: CramaTheme.editorialTheme,
            home: Scaffold(
              body: StudioScope(
                repository: repo,
                child: const InventoryScreen(),
              ),
            ),
          ),
        );
        await tester.tap(find.text('New material'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('operation-name')),
          'Test silk',
        );
        final save = find.widgetWithText(FilledButton, 'Save');
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(repo.materials.single.name, 'Test silk');
        final move = find.widgetWithText(TextButton, 'Record movement');
        await tester.ensureVisible(move);
        await tester.tap(move);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('operation-quantity')),
          '12.125',
        );
        final record = find.widgetWithText(FilledButton, 'Record movement');
        await tester.ensureVisible(record);
        await tester.tap(record);
        await tester.pumpAndSettle();
        expect(repo.materials.single.quantityMilli, 12125);
        final original = repo.materials.single;
        await expectLater(
          repo.saveMaterial(
            StudioMaterial.fromJson({...original.toJson(), 'archived': true}),
          ),
          throwsA(isA<BusinessException>()),
        );
        final history = find.widgetWithText(TextButton, 'Stock history');
        await tester.ensureVisible(history);
        await tester.tap(history);
        await tester.pumpAndSettle();
        expect(find.text('receive · 12.125 m'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        repo.dispose();
      },
    );
  }
  testWidgets('business profile edits are reflected in the shared repository', (
    tester,
  ) async {
    final repo = DemoBusinessRepository(seed: false);
    await tester.pumpWidget(
      MaterialApp(
        theme: CramaTheme.editorialTheme,
        home: StudioScope(
          repository: repo,
          child: const BusinessSettingsScreen(),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Edit business profile'));
    await tester.tap(find.text('Edit business profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('operation-legalName')),
      'Test Atelier',
    );
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(repo.businessProfile.legalName, 'Test Atelier');
    expect(find.text('Test Atelier'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
