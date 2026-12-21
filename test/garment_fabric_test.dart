import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crama/core/data/business_models.dart';
import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/data/fabric_estimator.dart';
import 'package:crama/core/routing/app_router.dart';
import 'package:crama/main.dart';

const sample = <String, double>{
  'chest': 36,
  'upperBust': 35,
  'underBust': 32,
  'waist': 30,
  'hips': 40,
  'shoulder': 15,
  'length': 40,
  'sleeveLength': 18,
  'sleeveRound': 12,
  'armhole': 16,
  'frontNeck': 6,
  'backNeck': 7,
  'bustPoint': 10,
  'bustDistance': 7,
  'inseam': 29,
  'thigh': 23,
  'knee': 16,
  'ankle': 14,
  'rise': 11,
  'topLength': 16,
  'bottomLength': 40,
  'drapeLength': 90,
  'drapeWidth': 30,
  'head': 22,
};
Map<String, double> measures(Garment g) => {
  for (final k in g.requiredMeasurements) k: sample[k.split('_').last]!,
};
void main() {
  test(
    'all 63 imported categories and sets match the backend and can be estimated',
    () {
      final source =
          jsonDecode(File('backend/garment-catalogue.json').readAsStringSync())
              as Map;
      expect(garmentMasterCatalog, hasLength(63));
      expect(
        garmentMasterCatalog.where((g) => g.id.startsWith('W')),
        hasLength(24),
      );
      expect(
        garmentMasterCatalog.where((g) => g.id.startsWith('M')),
        hasLength(16),
      );
      expect(
        garmentMasterCatalog.where((g) => g.id.startsWith('K')),
        hasLength(13),
      );
      expect(
        garmentMasterCatalog.where((g) => g.id.startsWith('S')),
        hasLength(10),
      );
      for (final g in garmentMasterCatalog) {
        final j = (source['garments'] as List).firstWhere(
          (j) => j['id'] == g.id,
        );
        expect(g.requiredMeasurements, j['measurements']);
        expect(g.variants, j['variants']);
        final result = estimateFabric(
          g,
          measures(g),
          fabricDefaultsFor(g),
          garmentCatalog,
        );
        expect(result['rows'], isNotEmpty, reason: g.name);
        for (final r in result['rows'] as List) {
          expect(r['metres'], greaterThan(0));
          expect(r['upperMetres'], greaterThanOrEqualTo(r['metres']));
        }
      }
    },
  );
  test(
    'pants use hip and length plus bolt width; no fixed four-metre rule',
    () {
      final g = garmentMasterCatalog.firstWhere((g) => g.id == 'M12');
      final m = {...measures(g), 'waist': 36.0, 'hips': 42.0, 'length': 40.0};
      final narrow = estimateFabric(g, m, {
        ...defaultFabricOptions,
        'mainWidth': 111.76,
      }, garmentCatalog);
      final wide = estimateFabric(g, m, {
        ...defaultFabricOptions,
        'mainWidth': 152.4,
      }, garmentCatalog);
      expect(
        (narrow['rows'] as List).first['metres'],
        greaterThan((wide['rows'] as List).first['metres']),
      );
      final taller = estimateFabric(
        g,
        {...m, 'length': 46.0},
        {...defaultFabricOptions, 'mainWidth': 111.76},
        garmentCatalog,
      );
      expect(
        taller['rows'][0]['metres'],
        greaterThan(narrow['rows'][0]['metres']),
      );
    },
  );
  test(
    'lehenga separates shell lining net and tiered cancan; allowance changes quantities',
    () {
      final g = garmentMasterCatalog.firstWhere((g) => g.id == 'W06');
      final o = {
        ...defaultFabricOptions,
        'lining': 'Full',
        'netLayers': 2,
        'cancanTiers': 2,
        'interfacing': true,
        'trim': true,
      };
      final result = estimateFabric(g, measures(g), o, garmentCatalog);
      expect(
        (result['rows'] as List).map((r) => r['material']),
        containsAll([
          'Cotton',
          'Lining',
          'Net / tulle',
          'Cancan',
          'Interfacing',
          'Border / lace',
        ]),
      );
      final more = estimateFabric(g, measures(g), {
        ...o,
        'netLayers': 3,
      }, garmentCatalog);
      double net(Map<String, dynamic> p) => (p['rows'] as List).firstWhere(
        (r) => r['material'] == 'Net / tulle',
      )['metres'];
      expect(net(more), greaterThan(net(result)));
      expect(
        () => estimateFabric(g, measures(g), {
          ...o,
          'cancanTiers': 5,
        }, garmentCatalog),
        throwsFormatException,
      );
      expect(
        () => estimateFabric(g, {}, o, garmentCatalog),
        throwsFormatException,
      );
      expect(
        () => estimateFabric(g, measures(g), {
          ...o,
          'shrinkage': 100,
        }, garmentCatalog),
        throwsFormatException,
      );
    },
  );
  test(
    'set components keep independent measurements and snapshots survive catalogue edits',
    () async {
      final repo = DemoBusinessRepository();
      final g = repo.garments.firstWhere((g) => g.id == 'S01');
      final options = {
        ...fabricDefaultsFor(g),
        'lining': 'Full',
        'netLayers': 1,
        'cancanTiers': 2,
      };
      final draft = OrderDraft(
        id: 'fabric-set',
        updatedAt: DateTime.now(),
        customerId: repo.customers.first.id,
        garmentId: g.id,
        measurements: measures(g),
        priceCents: 10000,
        dueDate: DateTime.now().add(const Duration(days: 1)),
        fabricOptions: options,
      );
      await repo.saveDraft(draft);
      expect(OrderDraft.fromJson(draft.toJson()).fabricOptions, options);
      final order = await repo.createOrder(draft);
      await repo.businessAction('PUT', 'garments/W06', {
        ...repo.garments.firstWhere((g) => g.id == 'W06').toJson(),
        'name': 'Changed lehenga',
        'archived': true,
      });
      final restored = StudioOrder.fromJson(order.toJson());
      expect(restored.garmentSpecs[1].name, 'Lehenga');
      final plan = estimateFabric(
        restored.garmentSpecs.first,
        restored.measurements,
        restored.fabricOptions!,
        restored.garmentSpecs,
      );
      expect(
        (plan['rows'] as List).where((r) => r['material'] == 'Cotton'),
        hasLength(3),
      );
      expect(restored.copyWith(stage: OrderStage.ready).fabricOptions, options);
      expect(repo.garments.firstWhere((g) => g.id == 'S01').archived, isTrue);
      final mixed = estimateFabric(
        restored.garmentSpecs.first,
        restored.measurements,
        {
          ...options,
          'componentMaterials': {
            'W17': {
              'mainFabric': 'Georgette',
              'mainWidth': 111.76,
              'lining': 'None',
            },
          },
        },
        restored.garmentSpecs,
      );
      expect(
        (mixed['rows'] as List).where((r) => r['material'] == 'Georgette'),
        hasLength(1),
      );
      expect(
        (mixed['rows'] as List).firstWhere(
          (r) => r['material'] == 'Georgette',
        )['widthCm'],
        111.76,
      );
      repo.dispose();
    },
  );
  testWidgets(
    'new trouser order retains its measurements and material configuration',
    (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = DemoBusinessRepository();
      appRouter.go('/orders/new');
      await tester.pumpWidget(CramaApp(repository: repo));
      await tester.pumpAndSettle();
      await tester.tap(find.text(repo.customers.first.name));
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Men'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ethnic Trousers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ethnic Trousers'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      for (final e in measures(
        repo.garments.firstWhere((g) => g.id == 'M12'),
      ).entries) {
        final f = find.byKey(ValueKey('measurement-${e.key}'));
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.enterText(f, '${e.value}');
      }
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('order-price')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('order-price')), '120');
      await tester.tap(find.byKey(const Key('order-continue')));
      await tester.pumpAndSettle();
      expect(repo.orders.first.garmentId, 'M12');
      expect(repo.orders.first.fabricOptions?['variant'], 'Straight');
      expect(repo.orders.first.garmentSpecs.first.id, 'M12');
      expect(repo.orders.first.measurements['inseam'], 29);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      repo.dispose();
    },
  );
  for (final width in [390.0, 1280.0]) {
    testWidgets('garment master and fabric estimate render at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = DemoBusinessRepository();
      appRouter.go('/fabric-estimate?id=M12');
      await tester.pumpWidget(CramaApp(repository: repo));
      await tester.pumpAndSettle();
      for (final e in measures(
        repo.garments.firstWhere((g) => g.id == 'M12'),
      ).entries) {
        final f = find.byKey(ValueKey('estimate-${e.key}'));
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.enterText(f, '${e.value}');
      }
      await tester.dragUntilVisible(
        find.text('Calculate fabric estimate').hitTestable(),
        find.byType(Scrollable).first,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calculate fabric estimate'));
      await tester.pumpAndSettle();
      expect(
        find.text('Estimated material list'),
        findsOneWidget,
        reason: tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .join(' | '),
      );
      expect(tester.takeException(), isNull);
      appRouter.go('/garment-master');
      await tester.pumpAndSettle();
      expect(find.text('Custom garment'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      repo.dispose();
    });
  }
}
