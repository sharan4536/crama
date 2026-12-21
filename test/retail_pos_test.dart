import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/data/operations_models.dart';
import 'package:crama/core/routing/app_router.dart';
import 'package:crama/core/theme/crama_theme.dart';
import 'package:crama/features/finance/presentation/financial_document.dart';
import 'package:crama/features/inventory/presentation/inventory_screen.dart';
import 'package:crama/features/retail/presentation/retail_pos_screen.dart';
import 'package:crama/main.dart';

void main() {
  setUp(() {
    appRouter.go('/dashboard');
  });

  testWidgets(
    'Ready-to-Wear SKU creation, stock adjustment, and duplicate SKU guard on InventoryScreen',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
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
              child: const InventoryScreen(initialTab: 'skus'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('New SKU'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('operation-skuCode')),
        'cr-krt-blk-l',
      );
      await tester.enterText(
        find.byKey(const Key('operation-name')),
        'Black Silk Kurta',
      );
      await tester.enterText(find.byKey(const Key('operation-color')), 'Black');
      await tester.enterText(
        find.byKey(const Key('operation-price')),
        '149.00',
      );
      await tester.enterText(find.byKey(const Key('operation-stockQty')), '4');

      final saveBtn = find.widgetWithText(FilledButton, 'Save');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.records('retail_skus').length, 1);
      final sku = repo.records('retail_skus').single;
      expect(sku['skuCode'], 'CR-KRT-BLK-L');
      expect(sku['stockQty'], 4);
      expect(sku['priceCents'], 14900);

      // Duplicate SKU code on another ID must fail cleanly.
      await expectLater(
        repo.businessAction('PUT', 'retail_skus/another-sku', {
          'skuCode': 'CR-KRT-BLK-L',
          'name': 'Duplicate',
          'category': 'Kurtas',
          'size': 'L',
          'color': 'Black',
          'priceCents': 10000,
        }),
        throwsA(isA<BusinessException>()),
      );

      await tester.tap(find.text('Adjust stock'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('operation-delta')), '3');
      await tester.enterText(
        find.byKey(const Key('operation-reason')),
        'New batch received',
      );
      final applyBtn = find.widgetWithText(FilledButton, 'Apply adjustment');
      await tester.ensureVisible(applyBtn);
      await tester.tap(applyBtn);
      await tester.pumpAndSettle();

      expect(repo.records('retail_skus').single['stockQty'], 7);
    },
  );

  for (final size in [const Size(390, 844), const Size(1280, 900)]) {
    testWidgets(
      'POS barcode scan checkout, receipt PDF, and exchange flow at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = DemoBusinessRepository(seed: true);
        await repo.saveProfile(
          const BusinessProfile(
            legalName: 'Crama Retail House',
            address: '12 Atelier Row',
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: CramaTheme.editorialTheme,
            home: StudioScope(repository: repo, child: const RetailPosScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // Scan exact SKU barcode via Enter submission.
        await tester.enterText(
          find.byKey(const Key('pos-sku-search')),
          'cr-ls-ivr-m',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(find.textContaining('In cart (1)'), findsOneWidget);

        // Complete sale.
        final completeBtn = find.text('Complete sale');
        await tester.ensureVisible(completeBtn);
        await tester.tap(completeBtn);
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Sale completed · POS-00001'),
          findsOneWidget,
        );
        final sale = repo.records('retail_sales').single;
        expect(sale['totalCents'], 12500);
        expect(
          repo
              .records('retail_skus')
              .firstWhere((s) => s['skuCode'] == 'CR-LS-IVR-M')['stockQty'],
          7,
        );

        // Receipt PDF renders valid bytes.
        final pdfBytes = await buildFinancialPdf('receipt', sale);
        expect(pdfBytes.length, greaterThan(500));

        // Switch to Sales & Returns and perform an exchange.
        final salesTab = find.textContaining('Sales & Returns (1)');
        await tester.ensureVisible(salesTab);
        await tester.tap(salesTab);
        await tester.pumpAndSettle();

        final returnBtn = find.text('Return / Exchange');
        await tester.ensureVisible(returnBtn);
        await tester.tap(returnBtn);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Exchange'));
        await tester.pumpAndSettle();

        // Increment return quantity for the sold shirt from 0 -> 1.
        await tester.tap(find.byIcon(Icons.add_circle_outline).first);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextField, 'Reason'),
          'Customer exchanged for different item',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Confirm exchange'));
        await tester.pumpAndSettle();

        expect(repo.records('retail_returns').length, 1);
        final ret = repo.records('retail_returns').single;
        expect(ret['kind'], 'exchange');
        expect(ret['returnedTotalCents'], 12500);
        // Returned shirt is restocked back to 8.
        expect(
          repo
              .records('retail_skus')
              .firstWhere((s) => s['skuCode'] == 'CR-LS-IVR-M')['stockQty'],
          8,
        );
        expect(repo.records('retail_sales').single['status'], 'returned');
      },
    );
  }

  testWidgets('Dashboard Quick Sale navigates to /pos', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CramaApp());
    await tester.pumpAndSettle();

    final quickSale = find.text('Quick Sale (POS)');
    await tester.ensureVisible(quickSale);
    await tester.tap(quickSale);
    await tester.pumpAndSettle();

    expect(find.text('Retail POS & Returns'), findsOneWidget);
    expect(find.text('Ivory Linen Camp Shirt'), findsOneWidget);
  });
}
