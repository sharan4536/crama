import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crama/core/routing/app_router.dart';
import 'package:crama/main.dart';
import 'package:crama/core/data/business_models.dart';
import 'package:crama/core/theme/crama_theme.dart';
import 'package:crama/features/auth/presentation/auth_screen.dart';
import 'package:crama/features/splash/presentation/splash_screen.dart';
import 'package:crama/features/new_order/presentation/new_order_flow.dart';
import 'package:crama/features/insights/presentation/ai_insights_screen.dart';
import 'package:crama/features/intelligence/presentation/intelligence_screen.dart';
import 'package:crama/features/billing/presentation/premium_invoice_screen.dart';
import 'package:crama/directory_screen.dart';
import 'package:crama/features/new_order/presentation/steps/select_garment_step.dart';
import 'package:crama/features/new_order/presentation/steps/capture_measurements_step.dart';

// Minimal 1x1 transparent PNG so offline widget tests can render screens
// that reference NetworkImage URLs without live network access.
final List<int> _kTransparentPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient();
}

class _FakeHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _kTransparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable(<List<int>>[_kTransparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    HttpOverrides.global = _TestHttpOverrides();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    for (final entry in {
      'DM Sans': 'DMSans.ttf',
      'Cormorant Garamond': 'CormorantGaramond.ttf',
    }.entries) {
      final loader = FontLoader(entry.key)
        ..addFont(rootBundle.load('assets/fonts/${entry.value}'));
      await loader.load();
    }
  });

  setUp(() {
    appRouter.go('/dashboard');
  });

  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
    'Desktop navigation reaches Dashboard, Orders, Customers, Inventory, and More',
    (WidgetTester tester) async {
      await setViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(const CramaApp());
      await tester.pumpAndSettle();

      expect(find.text('TOTAL COLLECTED'), findsOneWidget);

      await tester.tap(find.text('Orders').first);
      await tester.pumpAndSettle();
      expect(find.text('ORD-8924'), findsOneWidget);

      await tester.tap(find.text('Customers').first);
      await tester.pumpAndSettle();
      expect(find.text('Eleanor Vance'), findsOneWidget);

      await tester.tap(find.text('Inventory').first);
      await tester.pumpAndSettle();
      expect(find.text('New material'), findsOneWidget);

      await tester.tap(find.text('More').first);
      await tester.pumpAndSettle();
      expect(find.text('Subscription'), findsOneWidget);

      await tester.tap(find.text('Dashboard').first);
      await tester.pumpAndSettle();
      expect(find.text('TOTAL COLLECTED'), findsOneWidget);
    },
  );

  testWidgets(
    'Mobile bottom navigation switches across Dashboard, Orders, Customers, and More, plus Dashboard quick action to Inventory',
    (WidgetTester tester) async {
      await setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(const CramaApp());
      await tester.pumpAndSettle();

      expect(find.text('TOTAL COLLECTED'), findsOneWidget);

      await tester.ensureVisible(find.text('Update Stock'));
      await tester.tap(find.text('Update Stock'));
      await tester.pumpAndSettle();
      expect(find.text('New material'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.shopping_bag_rounded));
      await tester.pumpAndSettle();
      expect(find.text('ORD-8924'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.people_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Eleanor Vance'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Finances & Insights'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.dashboard_rounded));
      await tester.pumpAndSettle();
      expect(find.text('TOTAL COLLECTED'), findsOneWidget);
    },
  );

  testWidgets(
    'More screen navigates to Subscription and AI Action Sheet opens Copilot',
    (WidgetTester tester) async {
      await setViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(const CramaApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('More').first);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Subscription'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Subscription'));
      await tester.pumpAndSettle();
      expect(find.text('Room for your next chapter.'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Subscription'), findsOneWidget);

      await tester.tap(find.text('AI'));
      await tester.pumpAndSettle();
      expect(find.text('CRAMA Intelligence'), findsOneWidget);

      await tester.tap(find.text('Ask AI'));
      await tester.pumpAndSettle();
      expect(find.text('Boutique Copilot'), findsOneWidget);
    },
  );

  for (final entry in <String, Size>{
    'mobile': const Size(390, 844),
    'tablet': const Size(768, 1024),
    'desktop': const Size(1280, 900),
  }.entries) {
    testWidgets(
      'Core shell screens render at ${entry.key} (${entry.value.width.toInt()}x${entry.value.height.toInt()})',
      (WidgetTester tester) async {
        await setViewport(tester, entry.value);
        await tester.pumpWidget(const CramaApp());
        await tester.pumpAndSettle();

        final isDesktop = entry.value.width > 900;
        expect(find.text('TOTAL COLLECTED'), findsOneWidget);

        await tester.tap(
          isDesktop
              ? find.text('Orders').first
              : find.byIcon(Icons.shopping_bag_rounded),
        );
        await tester.pumpAndSettle();
        expect(find.text('ORD-8924'), findsOneWidget);

        await tester.tap(
          isDesktop
              ? find.text('Customers').first
              : find.byIcon(Icons.people_rounded),
        );
        await tester.pumpAndSettle();
        expect(find.text('Eleanor Vance'), findsOneWidget);

        await tester.tap(
          isDesktop ? find.text('More').first : find.byIcon(Icons.menu_rounded),
        );
        await tester.pumpAndSettle();
        await tester.drag(
          find.text('Business Management'),
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
        expect(find.text('Settings & Support'), findsOneWidget);
      },
    );
  }

  for (final viewport in <String, Size>{
    'mobile': const Size(390, 844),
    'tablet': const Size(768, 1024),
    'desktop': const Size(1280, 900),
  }.entries) {
    testWidgets('Every registered route lays out at ${viewport.key}', (
      tester,
    ) async {
      await setViewport(tester, viewport.value);
      final captureKey = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: captureKey, child: const CramaApp()),
      );
      for (final route in [
        '/dashboard',
        '/orders',
        '/orders/new',
        '/orders/ORD-8924',
        '/customers',
        '/inventory',
        '/more',
        '/search',
        '/ai',
        '/billing',
        '/customers/profile',
        '/settings',
        '/workers',
        '/analytics',
        '/subscription',
        '/intelligence',
        '/finance-settings',
        '/expenses',
        '/team-access',
      ]) {
        appRouter.go(route);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '$route at ${viewport.key}',
        );
        if (const bool.fromEnvironment('CRAMA_CAPTURE')) {
          final boundary =
              captureKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final directory = Directory('build/design-preview');
            await directory.create(recursive: true);
            await File(
              '${directory.path}/${viewport.key}-${route.substring(1).replaceAll('/', '-')}.png',
            ).writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
      }
    });

    testWidgets('Unregistered prototype screens lay out at ${viewport.key}', (
      tester,
    ) async {
      await setViewport(tester, viewport.value);
      for (final screen in <Widget>[
        const AuthScreen(),
        const SplashScreen(),
        const NewOrderFlow(),
        SelectGarmentStep(onSelected: (_) {}),
        CaptureMeasurementsStep(
          garment: garmentCatalog.first,
          controllers: {
            for (final key in measurementLabels.keys)
              key: TextEditingController(),
          },
          onChanged: () {},
        ),
        const AiInsightsScreen(),
        const IntelligenceScreen(),
        const PremiumInvoiceScreen(),
        const DirectoryScreen(),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: CramaTheme.editorialTheme,
            home: Scaffold(body: screen),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          tester.takeException(),
          isNull,
          reason: '${screen.runtimeType} at ${viewport.key}',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}
