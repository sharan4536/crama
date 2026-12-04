import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crama/core/routing/app_router.dart';
import 'package:crama/main.dart';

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
  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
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

      expect(find.text("TODAY'S REVENUE"), findsOneWidget);

      await tester.tap(find.text('Orders').first);
      await tester.pumpAndSettle();
      expect(find.text('ORD-8924'), findsOneWidget);

      await tester.tap(find.text('Customers').first);
      await tester.pumpAndSettle();
      expect(find.text('Eleanor Vance'), findsOneWidget);

      await tester.tap(find.text('Inventory').first);
      await tester.pumpAndSettle();
      expect(find.text('Midnight Velvet'), findsOneWidget);

      await tester.tap(find.text('More').first);
      await tester.pumpAndSettle();
      expect(find.text('Business Management'), findsOneWidget);

      await tester.tap(find.text('Dashboard').first);
      await tester.pumpAndSettle();
      expect(find.text("TODAY'S REVENUE"), findsOneWidget);
    },
  );

  testWidgets(
    'Mobile bottom navigation switches across Dashboard, Orders, Customers, and More, plus Dashboard quick action to Inventory',
    (WidgetTester tester) async {
      await setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(const CramaApp());
      await tester.pumpAndSettle();

      expect(find.text("TODAY'S REVENUE"), findsOneWidget);

      await tester.ensureVisible(find.text('Update Stock'));
      await tester.tap(find.text('Update Stock'));
      await tester.pumpAndSettle();
      expect(find.text('Midnight Velvet'), findsOneWidget);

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
      expect(find.text("TODAY'S REVENUE"), findsOneWidget);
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

      await tester.tap(find.text('Subscription'));
      await tester.pumpAndSettle();
      expect(find.text('Elevate Your Maison'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Business Management'), findsOneWidget);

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
        expect(find.text("TODAY'S REVENUE"), findsOneWidget);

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
        expect(find.text('Settings & Support'), findsOneWidget);
      },
    );
  }
}
