import 'dart:io';

import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/l10n/crama_l10n.dart';
import 'package:crama/core/l10n/locale_controller.dart';
import 'package:crama/core/routing/app_router.dart';
import 'package:crama/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> _extractPlaceholders(String text) {
  final matches = RegExp(r'\{([A-Za-z0-9_]+)\}').allMatches(text);
  return matches.map((m) => m.group(1)!).toSet();
}

String _unescapeDartSingleQuoted(String raw) {
  return raw
      .replaceAll(r"\'", "'")
      .replaceAll(r'\"', '"')
      .replaceAll(r'\$', r'$')
      .replaceAll(r'\n', '\n')
      .replaceAll(r'\\', r'\');
}

Set<String> _scanStaticTrLiterals(Directory libDir) {
  final keys = <String>{};
  final callPattern = RegExp(
    r"\.tr\(\s*'((?:[^'\\]|\\.)*)'\s*(?:,|\))",
    multiLine: true,
  );
  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final content = entity.readAsStringSync();
    for (final match in callPattern.allMatches(content)) {
      keys.add(_unescapeDartSingleQuoted(match.group(1)!));
    }
  }
  return keys;
}

void main() {
  group('CramaL10n dictionaries', () {
    test('all regional dictionaries share exact keys and placeholders', () {
      const codes = ['hi', 'te', 'ta', 'kn', 'ml'];
      final base = CramaL10n.dictionaries['hi']!;
      expect(base.length, greaterThanOrEqualTo(1000));

      for (final code in codes) {
        final dict = CramaL10n.dictionaries[code];
        expect(dict, isNotNull, reason: 'Missing dictionary for $code');
        expect(
          dict!.keys.toSet(),
          equals(base.keys.toSet()),
          reason: 'Key mismatch in $code dictionary',
        );
        for (final entry in dict.entries) {
          expect(
            entry.value.trim(),
            isNotEmpty,
            reason: 'Blank translation in $code for "${entry.key}"',
          );
          expect(
            _extractPlaceholders(entry.value),
            equals(_extractPlaceholders(entry.key)),
            reason:
                'Placeholder mismatch in $code for "${entry.key}" -> "${entry.value}"',
          );
        }
      }
    });

    test(
      'every static .tr literal in lib/ exists in all regional dictionaries',
      () {
        final libDir = Directory('lib');
        expect(libDir.existsSync(), isTrue);
        final staticKeys = _scanStaticTrLiterals(libDir);
        expect(staticKeys, isNotEmpty);

        for (final entry in CramaL10n.dictionaries.entries) {
          final missing = staticKeys.difference(entry.value.keys.toSet());
          expect(
            missing,
            isEmpty,
            reason: 'Missing static .tr keys in ${entry.key}: $missing',
          );
        }
      },
    );

    test('translate substitutes parameters in English and Indic languages', () {
      expect(
        CramaL10n.translate('en', '{qty} in stock', {'qty': 7}),
        '7 in stock',
      );
      expect(
        CramaL10n.translate('hi', '{qty} in stock', {'qty': 7}),
        contains('7'),
      );
      expect(CramaL10n.translate('te', 'Dashboard'), isNot('Dashboard'));
    });
  });

  group('LocaleController persistence', () {
    test('loads, saves, and validates supported language codes', () async {
      final store = MemoryLocaleStore();
      final controller = LocaleController(store: store);
      await controller.load();
      expect(controller.locale, const Locale('en'));

      await controller.setLocale(const Locale('kn'));
      expect(controller.locale, const Locale('kn'));
      expect(controller.currentLanguage, CramaLanguage.kannada);

      final reloaded = LocaleController(store: store);
      await reloaded.load();
      expect(reloaded.locale, const Locale('kn'));

      await store.writeLocaleCode('unsupported');
      await reloaded.load();
      expect(reloaded.locale, const Locale('en'));
    });
  });

  group('Regional UI switching and layout checks', () {
    setUp(() {
      appRouter.go('/dashboard');
    });

    testWidgets(
      'language selector switches locale across all Indian languages',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final store = MemoryLocaleStore();
        final controller = LocaleController(store: store);
        final repo = DemoBusinessRepository();

        await tester.pumpWidget(
          CramaApp(repository: repo, localeController: controller),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Choose language'));
        await tester.pumpAndSettle();

        expect(find.text('हिन्दी'), findsOneWidget);
        expect(find.text('తెలుగు'), findsOneWidget);
        expect(find.text('தமிழ்'), findsOneWidget);
        expect(find.text('ಕನ್ನಡ'), findsOneWidget);
        expect(find.text('മലയാളം'), findsOneWidget);

        await tester.tap(find.text('हिन्दी'));
        await tester.pumpAndSettle();

        expect(controller.locale, const Locale('hi'));
        expect(find.text(CramaL10n.translate('hi', 'Dashboard')), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'core routes render without layout overflow in all 5 regional languages',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controller = LocaleController(store: MemoryLocaleStore());
        final repo = DemoBusinessRepository();

        await tester.pumpWidget(
          CramaApp(repository: repo, localeController: controller),
        );
        await tester.pumpAndSettle();

        for (final size in const [Size(390, 844), Size(1280, 900)]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();

          for (final lang in const ['hi', 'te', 'ta', 'kn', 'ml']) {
            await controller.setLocale(Locale(lang));
            await tester.pumpAndSettle();

            for (final route in const [
              '/orders',
              '/customers',
              '/inventory',
              '/retail',
              '/staff',
              '/settings',
              '/more',
            ]) {
              appRouter.go(route);
              await tester.pumpAndSettle();
            }
            appRouter.go('/dashboard');
            await tester.pumpAndSettle();
          }
        }
      },
    );
  });
}
