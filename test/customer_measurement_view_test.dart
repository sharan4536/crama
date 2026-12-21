import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crama/core/data/business_models.dart';
import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/routing/app_router.dart';
import 'package:crama/features/crm/presentation/customer_measurements_view.dart';
import 'package:crama/main.dart';

void main() {
  for (final width in [390.0, 1280.0]) {
    testWidgets(
      'customer profile body map displays saved values without editing at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = DemoBusinessRepository();
        final original = Map.of(repo.customer('customer-1')!.measurements);
        appRouter.go('/customers/profile?id=customer-1');
        await tester.pumpWidget(CramaApp(repository: repo));
        await tester.pumpAndSettle();
        expect(find.text('Latest measurements'), findsOneWidget);
        expect(find.text('5 saved measurements'), findsOneWidget);
        final pin = find.byKey(const ValueKey('body-point-waist'));
        await tester.ensureVisible(pin);
        await tester.pumpAndSettle();
        await tester.tap(pin);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('active-measurement-input')), findsNothing);
        final field = find.byKey(const Key('customer-measurement-waist'));
        expect(tester.widget<TextFormField>(field).controller!.text, '26');
        expect(
          tester
              .widget<EditableText>(
                find.descendant(of: field, matching: find.byType(EditableText)),
              )
              .readOnly,
          isTrue,
        );
        final cm = find.descendant(
          of: find.byType(SegmentedButton<bool>),
          matching: find.text('cm'),
        );
        await tester.ensureVisible(cm);
        await tester.pumpAndSettle();
        await tester.tap(cm);
        await tester.pumpAndSettle();
        expect(tester.widget<TextFormField>(field).controller!.text, '66.04');
        expect(find.text('66.04 cm'), findsOneWidget);
        expect(repo.customer('customer-1')!.measurements, original);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        repo.dispose();
      },
    );
  }
  testWidgets(
    'saved customer labels use the matching order snapshot and refresh in the selected unit',
    (tester) async {
      const garment = Garment(
        id: 'custom-top',
        name: 'Original top',
        category: 'Custom',
        description: '',
        priceCents: 0,
        recipe: 'top',
        requiredMeasurements: ['chest', 'waist'],
        labels: {'chest': 'Original chest label', 'waist': 'Natural waist'},
      );
      var customer = Customer(
        id: 'customer',
        name: 'Customer',
        measurements: {'chest': 34, 'waist': 26},
      );
      final order = StudioOrder(
        id: 'order',
        customerId: customer.id,
        garmentId: garment.id,
        itemName: garment.name,
        createdAt: DateTime(2026, 12, 1),
        dueDate: DateTime(2026, 12, 20),
        priceCents: 100,
        measurements: customer.measurements,
        garmentSpecs: const [garment],
      );
      Future<void> render() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CustomerMeasurementsView(
                  key: const ValueKey('saved'),
                  customer: customer,
                  orders: [order],
                  catalog: [
                    Garment.fromJson({
                      ...garment.toJson(),
                      'labels': {'chest': 'Edited chest label'},
                    }),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await render();
      expect(find.text('Original chest label'), findsWidgets);
      expect(find.text('Edited chest label'), findsNothing);
      final cm = find.descendant(
        of: find.byType(SegmentedButton<bool>),
        matching: find.text('cm'),
      );
      await tester.tap(cm);
      await tester.pumpAndSettle();
      final field = find.byKey(const Key('customer-measurement-chest'));
      expect(tester.widget<TextFormField>(field).controller!.text, '86.36');
      customer = customer.withMeasurements({'chest': 36, 'waist': 28});
      await render();
      expect(tester.widget<TextFormField>(field).controller!.text, '91.44');
      expect(customer.measurements['chest'], 36);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('a customer without saved measurements keeps the empty state', (
    tester,
  ) async {
    final repo = DemoBusinessRepository();
    appRouter.go('/customers/profile?id=customer-2');
    await tester.pumpWidget(CramaApp(repository: repo));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Measurements will appear here after the first measured commission.',
      ),
      findsOneWidget,
    );
    expect(find.byType(CustomerMeasurementsView), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });
}
