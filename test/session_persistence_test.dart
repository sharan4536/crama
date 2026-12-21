import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/data/firebase_auth_api.dart';
import 'package:crama/features/auth/presentation/backend_gate.dart';

const _config = BackendConfig(
  apiUrl: 'https://example.test/cramaApi',
  firebaseApiKey: 'test-public-api-key',
);

void main() {
  test(
    'signIn persists refresh token and a fresh FirebaseAuthApi restores session and rotated token',
    () async {
      final store = MemorySessionStore();
      var refreshCalls = 0;

      MockClient makeClient() => MockClient((request) async {
        if (request.url.path.endsWith('accounts:signInWithPassword')) {
          return http.Response(
            jsonEncode({
              'idToken': 'id-1',
              'refreshToken': 'refresh-1',
              'localId': 'uid-1',
              'email': 'owner@crama.test',
              'expiresIn': '3600',
            }),
            200,
          );
        }
        if (request.url.path.endsWith('accounts:lookup')) {
          return http.Response(
            jsonEncode({
              'users': [
                {
                  'localId': 'uid-1',
                  'email': 'owner@crama.test',
                  'emailVerified': true,
                },
              ],
            }),
            200,
          );
        }
        if (request.url.host == 'securetoken.googleapis.com') {
          refreshCalls++;
          expect(request.bodyFields['refresh_token'], 'refresh-1');
          return http.Response(
            jsonEncode({
              'id_token': 'id-2',
              'refresh_token': 'refresh-2',
              'user_id': 'uid-1',
              'expires_in': '3600',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final first = FirebaseAuthApi(
        _config,
        client: makeClient(),
        sessionStore: store,
      );
      await first.signIn('owner@crama.test', 'secret-pass');
      expect(await store.readRefreshToken(), 'refresh-1');
      first.dispose();

      final restored = FirebaseAuthApi(
        _config,
        client: makeClient(),
        sessionStore: store,
      );
      expect(restored.signedIn, isFalse);
      final ok = await restored.restoreSession();
      expect(ok, isTrue);
      expect(refreshCalls, 1);
      expect(restored.signedIn, isTrue);
      expect(restored.userId, 'uid-1');
      expect(restored.email, 'owner@crama.test');
      expect(restored.emailVerified, isTrue);
      expect(await restored.token(), 'id-2');
      expect(await store.readRefreshToken(), 'refresh-2');

      restored.signOut();
      expect(restored.signedIn, isFalse);
      expect(await store.readRefreshToken(), isNull);
      restored.dispose();
    },
  );

  test(
    'restoreSession returns false when store is empty or refresh token is rejected',
    () async {
      final store = MemorySessionStore();
      final emptyAuth = FirebaseAuthApi(
        _config,
        client: MockClient((_) async => http.Response('{}', 500)),
        sessionStore: store,
      );
      expect(await emptyAuth.restoreSession(), isFalse);
      emptyAuth.dispose();

      await store.writeRefreshToken('revoked-token');
      final rejectedAuth = FirebaseAuthApi(
        _config,
        client: MockClient((request) async {
          if (request.url.host == 'securetoken.googleapis.com') {
            return http.Response(
              '{"error":{"code":400,"message":"INVALID_REFRESH_TOKEN"}}',
              400,
            );
          }
          return http.Response('{}', 500);
        }),
        sessionStore: store,
      );
      expect(await rejectedAuth.restoreSession(), isFalse);
      expect(rejectedAuth.signedIn, isFalse);
      expect(await store.readRefreshToken(), isNull);
      rejectedAuth.dispose();
    },
  );

  test(
    'restoreSession preserves stored refresh token on transient failure so retry succeeds',
    () async {
      final store = MemorySessionStore();
      await store.writeRefreshToken('refresh-offline');
      var online = false;

      final auth = FirebaseAuthApi(
        _config,
        sessionStore: store,
        client: MockClient((request) async {
          if (!online) {
            return http.Response('{"error":{"message":"unavailable"}}', 503);
          }
          if (request.url.host == 'securetoken.googleapis.com') {
            return http.Response(
              jsonEncode({
                'id_token': 'id-online',
                'refresh_token': 'refresh-online',
                'user_id': 'uid-2',
                'expires_in': '3600',
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'users': [
                {
                  'localId': 'uid-2',
                  'email': 'staff@crama.test',
                  'emailVerified': true,
                },
              ],
            }),
            200,
          );
        }),
      );

      await expectLater(
        auth.restoreSession(),
        throwsA(isA<BusinessException>()),
      );
      expect(auth.signedIn, isFalse);
      expect(await store.readRefreshToken(), 'refresh-offline');

      online = true;
      expect(await auth.restoreSession(), isTrue);
      expect(auth.signedIn, isTrue);
      expect(await store.readRefreshToken(), 'refresh-online');
      auth.dispose();
    },
  );

  testWidgets(
    'BackendGate restores saved session and offers retry when offline',
    (tester) async {
      final store = MemorySessionStore();
      await store.writeRefreshToken('saved-refresh');
      var online = false;

      final auth = FirebaseAuthApi(
        _config,
        sessionStore: store,
        client: MockClient((request) async {
          if (!online) {
            return http.Response('{"error":{"message":"offline"}}', 503);
          }
          if (request.url.host == 'securetoken.googleapis.com') {
            return http.Response(
              jsonEncode({
                'id_token': 'id-ok',
                'refresh_token': 'saved-refresh-2',
                'user_id': 'uid-gate',
                'expires_in': '3600',
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'users': [
                {
                  'localId': 'uid-gate',
                  'email': 'boutique@crama.test',
                  'emailVerified': false,
                },
              ],
            }),
            200,
          );
        }),
      );

      await tester.pumpWidget(BackendGate(config: _config, auth: auth));
      await tester.pumpAndSettle();

      expect(find.text('Reconnect your studio.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      online = true;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('A studio of your own.'), findsOneWidget);
      expect(find.textContaining('boutique@crama.test'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      auth.dispose();
    },
  );
}
