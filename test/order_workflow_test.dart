import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crama/core/data/business_models.dart';
import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/routing/app_router.dart';
import 'package:crama/main.dart';

void main() {
  test('integer money parsing and formatting preserve cents', () {
    expect(parseMoney('250.50'), 25050);
    expect(parseMoney('0.01'), 1);
    for (final value in ['-1', 'NaN', '1.005', 'Infinity', '', '1,000']) {
      expect(parseMoney(value), isNull);
    }
    expect(formatMoney(123456), '\$1,234.56');
  });
  test(
    'orders validate, submit once, remove their draft and retain measurements',
    () async {
      final repository = DemoBusinessRepository();
      final draft = OrderDraft(
        id: 'draft-idempotent',
        updatedAt: DateTime.now(),
        customerId: 'customer-1',
        garmentId: 'gown-a-line',
        measurements: {
          'chest': 34,
          'waist': 26,
          'hips': 36,
          'shoulder': 16,
          'length': 54,
        },
        priceCents: 25050,
        depositCents: 10000,
        dueDate: DateTime.now().add(const Duration(days: 7)),
      );
      await repository.saveDraft(draft);
      final order = await repository.createOrder(draft);
      final duplicate = await repository.createOrder(draft);
      expect(duplicate.id, order.id);
      expect(repository.orders.length, 4);
      expect(repository.drafts, isEmpty);
      expect(order.balanceCents, 15050);
      expect(repository.customer('customer-1')!.measurements['chest'], 34);
      await expectLater(
        repository.recordPayment(order.id, 15051),
        throwsA(isA<BusinessException>()),
      );
      await repository.recordPayment(order.id, 15050, operationId: 'payment-1');
      await repository.recordPayment(order.id, 15050, operationId: 'payment-1');
      expect(repository.order(order.id)!.balanceCents, 0);
      await expectLater(
        repository.changeOrderStage(order.id, OrderStage.delivered),
        throwsA(isA<BusinessException>()),
      );
      await repository.changeOrderStage(order.id, OrderStage.ready);
      await repository.changeOrderStage(order.id, OrderStage.delivered);
      await expectLater(
        repository.changeOrderStage(order.id, OrderStage.inProgress),
        throwsA(isA<BusinessException>()),
      );
      repository.dispose();
    },
  );
  test('invalid and missing measurements do not create an order', () async {
    final repository = DemoBusinessRepository();
    final draft = OrderDraft(
      id: 'invalid',
      updatedAt: DateTime.now(),
      customerId: 'customer-1',
      garmentId: 'gown-a-line',
      priceCents: 100,
      dueDate: DateTime.now().add(const Duration(days: 7)),
    );
    await expectLater(
      repository.createOrder(draft),
      throwsA(isA<BusinessException>()),
    );
    expect(repository.orders.length, 3);
    repository.dispose();
  });
  for (final viewport in {
    'mobile': const Size(390, 844),
    'desktop': const Size(1280, 900),
  }.entries) {
    testWidgets('Create, pay and complete a commission on ${viewport.key}', (
      tester,
    ) async {
      tester.view.physicalSize = viewport.value;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = DemoBusinessRepository();
      appRouter.go('/dashboard');
      await tester.pumpWidget(CramaApp(repository: repository));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('New Order'));
      await tester.tap(find.text('New Order'));
      await tester.pumpAndSettle();
      expect(find.text('Who are we creating for?'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a customer to continue.'), findsOneWidget);
      await tester.ensureVisible(find.text('Eleanor Vance'));
      await tester.tap(find.text('Eleanor Vance'));
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('A-Line Silhouette'));
      await tester.tap(find.text('A-Line Silhouette'));
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a measurement from 0 to 400 inches.'),
        findsWidgets,
      );
      await tester.ensureVisible(find.text('Load previous measurements'));
      await tester.tap(find.text('Load previous measurements'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('measurement-chest')))
            .controller!
            .text,
        '34.0',
      );
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('order-price')));
      await tester.enterText(find.byKey(const Key('order-price')), '250.50');
      await tester.ensureVisible(find.byKey(const Key('order-deposit')));
      await tester.enterText(find.byKey(const Key('order-deposit')), '100.00');
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      final created = repository.orders.first;
      expect(created.id, 'ORD-8925');
      expect(created.priceCents, 25050);
      expect(created.paidCents, 10000);
      expect(find.text('ORD-8925'), findsWidgets);
      expect(find.text('\$150.50'), findsOneWidget);
      await tester.ensureVisible(find.text('Record payment received'));
      await tester.tap(find.text('Record payment received'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('payment-amount')), '150.50');
      await tester.tap(find.text('Record payment'));
      await tester.pumpAndSettle();
      expect(repository.order(created.id)!.balanceCents, 0);
      await tester.ensureVisible(find.text('Mark ready for pickup'));
      await tester.tap(find.text('Mark ready for pickup'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Mark delivered'));
      await tester.tap(find.text('Mark delivered'));
      await tester.pumpAndSettle();
      expect(repository.order(created.id)!.stage, OrderStage.delivered);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      repository.dispose();
    });
  }
  testWidgets(
    'New customer and draft survive closing and resuming the workflow',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = DemoBusinessRepository();
      appRouter.go('/orders');
      await tester.pumpWidget(CramaApp(repository: repository));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New order'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New customer'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('customer-name')),
        'Zoe Atelier',
      );
      await tester.tap(find.text('Save customer'));
      await tester.pumpAndSettle();
      expect(repository.customers.last.name, 'Zoe Atelier');
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Leather Goods'));
      await tester.tap(find.text('Leather Goods'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Leather Holdall'));
      await tester.tap(find.text('Leather Holdall'));
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      expect(
        find.text('This item does not require body measurements.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('order-price')));
      await tester.enterText(find.byKey(const Key('order-price')), '750.25');
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(repository.drafts.single.priceCents, 75025);
      await tester.tap(find.byTooltip('Close order'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Resume'));
      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('order-price')))
            .controller!
            .text,
        '750.25',
      );
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      expect(repository.drafts, isEmpty);
      expect(repository.orders.first.priceCents, 75025);
      await tester.pumpWidget(const SizedBox.shrink());
      repository.dispose();
    },
  );
}
