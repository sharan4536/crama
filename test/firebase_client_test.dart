import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:crama/core/data/business_models.dart';
import 'package:crama/core/data/business_repository.dart';
import 'package:crama/core/data/firebase_auth_api.dart';
import 'package:crama/core/data/firebase_business_repository.dart';

const config = BackendConfig(
  apiUrl: 'https://example.test/cramaApi',
  firebaseApiKey: 'test-public-api-key',
);
Map<String, dynamic> session() => {
  'idToken': 'test-id-token',
  'refreshToken': 'test-refresh-token',
  'localId': 'test-user',
  'email': 'owner@example.test',
  'expiresIn': '3600',
};
FirebaseAuthApi createAuth() => FirebaseAuthApi(
  config,
  client: MockClient((request) async {
    if (request.url.path.endsWith('accounts:lookup')) {
      return http.Response(
        jsonEncode({
          'users': [
            {'emailVerified': true, 'email': 'owner@example.test'},
          ],
        }),
        200,
      );
    }
    if (request.url.host == 'securetoken.googleapis.com') {
      return http.Response(
        jsonEncode({
          'id_token': 'refreshed-id-token',
          'refresh_token': 'refreshed-refresh-token',
          'expires_in': '3600',
        }),
        200,
      );
    }
    return http.Response(jsonEncode(session()), 200);
  }),
);
void main() {
  test(
    'revoked workspace access clears cached records before returning to sign-in',
    () async {
      final auth = createAuth();
      await auth.signIn('owner@example.test', 'emulator-password');
      var calls = 0;
      final customer = Customer(
        id: 'private-customer',
        name: 'Previously authorized',
      );
      final repo = FirebaseBusinessRepository(
        api: FirebaseApiClient(
          auth,
          client: MockClient((request) async {
            if (++calls == 1) {
              return http.Response(
                jsonEncode({
                  'workspace': {
                    'name': 'Studio',
                    'revision': 1,
                    'memberRole': 'owner',
                  },
                  'customers': [customer.toJson()],
                  'orders': [],
                  'drafts': [],
                  'employees': [
                    {'id': 'salary-record'},
                  ],
                }),
                200,
              );
            }
            return http.Response(
              '{"error":"You do not have access to this workspace."}',
              403,
            );
          }),
        ),
        workspaceId: 'studio',
        workspaceName: 'Studio',
      );
      await repo.refresh();
      expect(repo.customers.length, 1);
      await expectLater(repo.refresh(), throwsA(isA<BusinessException>()));
      expect(repo.customers, isEmpty);
      expect(repo.records('employees'), isEmpty);
      expect(auth.signedIn, isFalse);
      repo.dispose();
      auth.dispose();
    },
  );
  test(
    'financial deltas merge changed rows and role changes clear private caches',
    () async {
      final auth = createAuth();
      await auth.signIn('owner@example.test', 'emulator-password');
      var calls = 0;
      final repo = FirebaseBusinessRepository(
        api: FirebaseApiClient(
          auth,
          client: MockClient((request) async {
            calls++;
            if (calls > 1) expect(request.url.queryParameters['role'], 'owner');
            return http.Response(
              jsonEncode({
                'workspace': {
                  'name': 'Studio',
                  'revision': calls,
                  'memberRole': calls == 3 ? 'staff' : 'owner',
                  'currency': 'INR',
                  'collectionRevisions': calls == 3 ? {} : {'employees': calls},
                },
                if (calls == 1) ...{
                  'customers': [],
                  'orders': [],
                  'drafts': [],
                },
                if (calls == 2) 'deltas': ['employees'],
                'employees': calls == 3
                    ? []
                    : [
                        {'id': 'a', 'name': calls == 1 ? 'Before' : 'After'},
                        if (calls == 1) {'id': 'b', 'name': 'Unchanged'},
                      ],
                if (calls == 3) ...{'expenses': [], 'payroll': []},
              }),
              200,
            );
          }),
        ),
        workspaceId: 'studio',
        workspaceName: 'Studio',
      );
      await repo.refresh();
      await repo.refresh();
      expect(repo.records('employees').length, 2);
      expect(
        repo.records('employees').firstWhere((e) => e['id'] == 'a')['name'],
        'After',
      );
      await repo.refresh();
      expect(repo.memberRole, 'staff');
      expect(repo.records('employees'), isEmpty);
      repo.dispose();
      auth.dispose();
    },
  );
  testWidgets(
    'sync checks once per minute, pauses in background and refreshes on return',
    (tester) async {
      final auth = createAuth();
      await auth.signIn('owner@example.test', 'emulator-password');
      var reads = 0;
      final repository = FirebaseBusinessRepository(
        api: FirebaseApiClient(
          auth,
          client: MockClient((_) async {
            reads++;
            return reads == 1
                ? http.Response(
                    jsonEncode({
                      'workspace': {
                        'name': 'Studio',
                        'revision': 0,
                        'collectionRevisions': {
                          'customers': 0,
                          'orders': 0,
                          'drafts': 0,
                        },
                      },
                      'customers': [],
                      'orders': [],
                      'drafts': [],
                    }),
                    200,
                  )
                : http.Response('', 304);
          }),
        ),
        workspaceId: 'studio-1',
        workspaceName: 'Studio',
      );
      await repository.start();
      await tester.pump(const Duration(seconds: 59));
      expect(reads, 1);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(reads, 2);
      repository.setForeground(false);
      await tester.pump(const Duration(minutes: 10));
      expect(reads, 2);
      repository.setForeground(true);
      await tester.pump();
      expect(reads, 3);
      repository.dispose();
      auth.dispose();
    },
  );
  test(
    'partial sync preserves unchanged lists and sends collection versions',
    () async {
      final auth = createAuth();
      await auth.signIn('owner@example.test', 'emulator-password');
      var reads = 0, notifications = 0;
      final customer = Customer(id: 'customer-a', name: 'Cached customer');
      final repository = FirebaseBusinessRepository(
        api: FirebaseApiClient(
          auth,
          client: MockClient((request) async {
            reads++;
            if (reads > 1) {
              expect(request.url.queryParameters['customersRevision'], '1');
            }
            if (reads == 3) return http.Response('', 304);
            return http.Response(
              jsonEncode({
                'workspace': {
                  'name': 'Studio',
                  'revision': reads,
                  'collectionRevisions': {
                    'customers': 1,
                    'orders': reads,
                    'drafts': 0,
                  },
                },
                if (reads == 1) 'customers': [customer.toJson()],
                'orders': [],
                if (reads == 1) 'drafts': [],
              }),
              200,
            );
          }),
        ),
        workspaceId: 'studio-1',
        workspaceName: 'Studio',
      )..addListener(() => notifications++);
      await repository.refresh();
      await repository.refresh();
      expect(repository.customers.single.id, customer.id);
      expect(notifications, 2);
      await repository.refresh();
      expect(
        notifications,
        2,
        reason: 'Unchanged checks must not rebuild the workspace',
      );
      repository.dispose();
      auth.dispose();
    },
  );
  test(
    'sign-in and token refresh use Firebase REST without persisting credentials',
    () async {
      final auth = createAuth();
      await auth.signIn('owner@example.test', 'emulator-password');
      expect(auth.signedIn, isTrue);
      expect(auth.emailVerified, isTrue);
      expect(await auth.token(), 'test-id-token');
      expect(await auth.token(forceRefresh: true), 'refreshed-id-token');
      auth.signOut();
      expect(auth.signedIn, isFalse);
      expect(auth.userId, isNull);
      await expectLater(auth.token(), throwsA(isA<BusinessException>()));
      auth.dispose();
    },
  );
  test(
    'remote repository uses authorized snapshots and server-confirmed writes',
    () async {
      final auth = createAuth();
      await auth.signIn('owner@example.test', 'emulator-password');
      final customer = Customer(id: 'customer-a', name: 'Remote Customer');
      final draft = OrderDraft(
        id: 'draft-a',
        updatedAt: DateTime.now(),
        customerId: customer.id,
        garmentId: 'leather-holdall',
        priceCents: 12345,
        dueDate: DateTime.now().add(const Duration(days: 7)),
      );
      final saved = StudioOrder(
        id: 'ORD-0001',
        customerId: customer.id,
        garmentId: 'leather-holdall',
        itemName: 'Leather Holdall',
        priceCents: 12345,
        dueDate: draft.dueDate!,
        createdAt: DateTime.now(),
      );
      var requests = 0;
      final client = MockClient((request) async {
        requests++;
        expect(request.headers['Authorization'], 'Bearer test-id-token');
        if (request.method == 'POST') {
          expect(jsonDecode(request.body)['id'], draft.id);
          return http.Response(jsonEncode(saved.toJson()), 201);
        }
        return http.Response(
          jsonEncode({
            'workspace': {'name': 'Remote Studio', 'revision': 1},
            'customers': [customer.toJson()],
            'orders': [],
            'drafts': [],
          }),
          200,
        );
      });
      final repository = FirebaseBusinessRepository(
        api: FirebaseApiClient(auth, client: client),
        workspaceId: 'studio-1',
        workspaceName: 'Remote Studio',
      );
      await repository.refresh();
      expect(repository.customers.single.id, customer.id);
      final result = await repository.createOrder(draft);
      expect(result.id, 'ORD-0001');
      expect(repository.orders.single.priceCents, 12345);
      expect(requests, 2);
      expect(repository.isDemo, isFalse);
      expect(repository.syncError, isNull);
      repository.dispose();
      auth.dispose();
    },
  );
  test('failed remote writes do not manufacture an order in the UI', () async {
    final auth = createAuth();
    await auth.signIn('owner@example.test', 'emulator-password');
    final customer = Customer(id: 'customer-a', name: 'Remote Customer');
    final client = MockClient(
      (request) async => request.method == 'GET'
          ? http.Response(
              jsonEncode({
                'workspace': {'name': 'Studio', 'revision': 1},
                'customers': [customer.toJson()],
                'orders': [],
                'drafts': [],
              }),
              200,
            )
          : http.Response(jsonEncode({'error': 'Save unavailable.'}), 503),
    );
    final repository = FirebaseBusinessRepository(
      api: FirebaseApiClient(auth, client: client),
      workspaceId: 'studio-1',
      workspaceName: 'Studio',
    );
    await repository.refresh();
    await expectLater(
      repository.createOrder(
        OrderDraft(
          id: 'draft-a',
          updatedAt: DateTime.now(),
          customerId: customer.id,
          garmentId: 'leather-holdall',
          priceCents: 100,
          dueDate: DateTime.now().add(const Duration(days: 7)),
        ),
      ),
      throwsA(isA<BusinessException>()),
    );
    expect(repository.orders, isEmpty);
    repository.dispose();
    auth.dispose();
  });
  test('production configuration rejects insecure remote URLs', () {
    expect(
      () => config.validateUrl('http://remote.example.test/api'),
      throwsA(isA<BusinessException>()),
    );
    expect(
      () => config.validateUrl('https://user:password@example.test'),
      throwsA(isA<BusinessException>()),
    );
  });
}
