import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crama/core/data/business_models.dart';
import 'package:crama/shared/widgets/measurement_studio.dart';

void main() {
  Future<Map<String, TextEditingController>> mount(
    WidgetTester tester,
    double width, {
    String id = 'gown-a-line',
  }) async {
    tester.view.physicalSize = Size(width, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final g = garmentCatalog.firstWhere((g) => g.id == id);
    final values = {
      for (final k in g.requiredMeasurements) k: TextEditingController(),
    };
    addTearDown(() {
      for (final c in values.values) {
        c.dispose();
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: MeasurementStudio(
                garment: g,
                controllers: values,
                onChanged: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return values;
  }

  testWidgets(
    'desktop hover highlights anatomy and clicking focuses its linked field',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final values = await mount(tester, 1200);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(find.byKey(const ValueKey('body-point-waist'))),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Waist highlighted on measurement map'),
        findsOneWidget,
      );
      final canvas = find.byKey(const Key('measurement-body-canvas'));
      final size = tester.getSize(canvas);
      final scale = size.height / 520;
      await mouse.moveTo(
        tester.getTopLeft(canvas) + Offset(size.width / 2, 228 * scale),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Waist highlighted on measurement map'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('body-point-waist')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: find.byKey(const Key('measurement-waist')),
                matching: find.byType(EditableText),
              ),
            )
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(find.byKey(const Key('measurement-waist')), '32');
      await tester.pumpAndSettle();
      expect(values['waist']!.text, '32');
      expect(find.text('32 in'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    },
  );
  testWidgets(
    'mobile body point opens an editor, validates and updates the same measurement',
    (tester) async {
      final values = await mount(tester, 390);
      await tester.tap(find.byKey(const ValueKey('body-point-waist')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('active-measurement-input')),
        '-1',
      );
      await tester.tap(find.text('Save measurement'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('active-measurement-input')), findsOneWidget);
      expect(
        find.text('Enter a measurement from 0 to 400 inches.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('active-measurement-input')),
        '28.5',
      );
      await tester.tap(find.text('Save measurement'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('active-measurement-input')), findsNothing);
      expect(values['waist']!.text, '28.5');
      expect(find.text('28.5 in'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'set components retain their separate values and custom fields remain editable',
    (tester) async {
      final values = await mount(tester, 1200, id: 'S01');
      values['W06_waist']!.text = '30';
      values['W01_waist']!.text = '29';
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Dupatta'));
      await tester.pumpAndSettle();
      expect(find.text('FABRIC DIMENSIONS'), findsOneWidget);
      expect(values['W06_waist']!.text, '30');
      expect(values['W01_waist']!.text, '29');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Blouse'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('measurement-W01_backNeck')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('measurement-W01_backNeck')));
      await tester.pumpAndSettle();
      expect(find.textContaining('BACK VIEW'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
