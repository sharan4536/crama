import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:crama/core/data/firebase_auth_api.dart';
import 'package:crama/features/auth/presentation/auth_screen.dart';

void main() {
  testWidgets(
    'reset confirmation blocks duplicate sends and permits resend after cooldown',
    (tester) async {
      var sends = 0;
      final pending = Completer<http.Response>();
      final auth = FirebaseAuthApi(
        const BackendConfig(
          apiUrl: 'https://example.test/api',
          firebaseApiKey: 'test-key',
        ),
        client: MockClient((request) {
          sends++;
          expect(jsonDecode(request.body)['requestType'], 'PASSWORD_RESET');
          return sends == 1
              ? pending.future
              : Future.value(http.Response('{}', 200));
        }),
      );
      await tester.pumpWidget(MaterialApp(home: AuthScreen(auth: auth)));
      await tester.enterText(
        find.byType(TextFormField).first,
        'owner@example.test',
      );
      final reset = find.widgetWithText(TextButton, 'Forgot password?');
      await tester.ensureVisible(reset);
      for (var n = 0; n < 5; n++) {
        await tester.tap(reset);
      }
      await tester.pump();
      expect(sends, 1);
      pending.complete(http.Response('{}', 200));
      await tester.pumpAndSettle();
      expect(find.text('Reset email sent'), findsOneWidget);
      expect(
        find.textContaining('Check your inbox and spam folder'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, 'Resend in 60s'),
            )
            .onPressed,
        isNull,
      );
      await tester.pump(const Duration(seconds: 60));
      await tester.pump();
      await tester.ensureVisible(reset);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(sends, 2);
      await tester.pumpWidget(const SizedBox());
      auth.dispose();
    },
  );

  testWidgets(
    'failed reset shows an error without claiming an email was sent',
    (tester) async {
      final auth = FirebaseAuthApi(
        const BackendConfig(
          apiUrl: 'https://example.test/api',
          firebaseApiKey: 'test-key',
        ),
        client: MockClient(
          (_) async => http.Response(
            '{"error":{"message":"TOO_MANY_ATTEMPTS_TRY_LATER"}}',
            400,
          ),
        ),
      );
      await tester.pumpWidget(MaterialApp(home: AuthScreen(auth: auth)));
      await tester.enterText(
        find.byType(TextFormField).first,
        'owner@example.test',
      );
      final reset = find.text('Forgot password?');
      await tester.ensureVisible(reset);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(find.text('Reset email sent'), findsNothing);
      expect(
        find.text('Too many attempts. Please try again later.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
      auth.dispose();
    },
  );
}
