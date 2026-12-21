import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'business_repository.dart';
import 'firebase_project_config.dart';

abstract class SessionStore {
  Future<String?> readRefreshToken();
  Future<void> writeRefreshToken(String token);
  Future<String?> readLastWorkspaceId(String userId);
  Future<void> writeLastWorkspaceId(String userId, String workspaceId);
  Future<void> clear();
}

class MemorySessionStore implements SessionStore {
  String? _refreshToken;
  final Map<String, String> _workspaces = {};

  @override
  Future<String?> readRefreshToken() async => _refreshToken;

  @override
  Future<void> writeRefreshToken(String token) async {
    _refreshToken = token;
  }

  @override
  Future<String?> readLastWorkspaceId(String userId) async =>
      _workspaces[userId];

  @override
  Future<void> writeLastWorkspaceId(String userId, String workspaceId) async {
    _workspaces[userId] = workspaceId;
  }

  @override
  Future<void> clear() async {
    _refreshToken = null;
    _workspaces.clear();
  }
}

class SecureSessionStore implements SessionStore {
  static const _accountName = 'com.crama.app.crama.auth';
  static const _refreshKey = 'crama_firebase_refresh_token';
  static const _workspacePrefix = 'crama_last_workspace_';

  final FlutterSecureStorage _storage;

  SecureSessionStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accountName: _accountName,
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
            mOptions: MacOsOptions(
              accountName: _accountName,
              accessibility: KeychainAccessibility.first_unlock_this_device,
              // Ad-hoc / non-App-Store macOS builds do not carry a Data Protection
              // keychain provisioning profile; login keychain works everywhere.
              usesDataProtectionKeychain: false,
            ),
          );

  @override
  Future<String?> readRefreshToken() async {
    try {
      return await _storage.read(key: _refreshKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeRefreshToken(String token) async {
    try {
      await _storage.write(key: _refreshKey, value: token);
    } catch (_) {
      // Do not fail active sign-in if platform secure storage is unavailable.
    }
  }

  @override
  Future<String?> readLastWorkspaceId(String userId) async {
    try {
      return await _storage.read(key: '$_workspacePrefix$userId');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeLastWorkspaceId(String userId, String workspaceId) async {
    try {
      await _storage.write(key: '$_workspacePrefix$userId', value: workspaceId);
    } catch (_) {
      // Non-critical preference.
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _refreshKey);
    } catch (_) {
      // Ignore storage deletion failures during sign-out.
    }
  }
}

class _SessionRejectedException extends BusinessException {
  const _SessionRejectedException(super.message);
}

class BackendConfig {
  final String apiUrl, firebaseApiKey, authUrl, tokenUrl;
  const BackendConfig({
    required this.apiUrl,
    required this.firebaseApiKey,
    this.authUrl = 'https://identitytoolkit.googleapis.com/v1',
    this.tokenUrl = 'https://securetoken.googleapis.com/v1/token',
  });
  static const environment = BackendConfig(
    apiUrl: String.fromEnvironment(
      'CRAMA_API_URL',
      defaultValue: FirebaseProjectConfig.apiUrl,
    ),
    firebaseApiKey: String.fromEnvironment(
      'FIREBASE_API_KEY',
      defaultValue: FirebaseProjectConfig.apiKey,
    ),
    authUrl: String.fromEnvironment(
      'FIREBASE_AUTH_URL',
      defaultValue: 'https://identitytoolkit.googleapis.com/v1',
    ),
    tokenUrl: String.fromEnvironment(
      'FIREBASE_TOKEN_URL',
      defaultValue: 'https://securetoken.googleapis.com/v1/token',
    ),
  );
  bool get isConfigured => apiUrl.isNotEmpty && firebaseApiKey.isNotEmpty;
  Uri validateUrl(String value) {
    final uri = Uri.parse(value);
    final local = uri.host == 'localhost' || uri.host == '127.0.0.1';
    if (!uri.hasAuthority ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.scheme != 'https' &&
            !(kDebugMode && local && uri.scheme == 'http'))) {
      throw const BusinessException('A secure backend URL is required.');
    }
    return uri;
  }
}

class FirebaseAuthApi extends ChangeNotifier {
  final BackendConfig config;
  final http.Client client;
  final SessionStore sessionStore;
  String? _idToken, _refreshToken, userId, email;
  bool emailVerified = false;
  DateTime _expiresAt = DateTime(1970);
  Future<String>? _refreshing;
  FirebaseAuthApi(
    this.config, {
    http.Client? client,
    SessionStore? sessionStore,
  }) : client = client ?? http.Client(),
       sessionStore = sessionStore ?? MemorySessionStore() {
    config.validateUrl(config.apiUrl);
    config.validateUrl(config.authUrl);
    config.validateUrl(config.tokenUrl);
  }
  bool get signedIn => _idToken != null;
  Future<Map<String, dynamic>> _auth(
    String method,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse(
      '${config.authUrl}/accounts:$method',
    ).replace(queryParameters: {'key': config.firebaseApiKey});
    final response = await client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      final code = (result['error'] as Map?)?['message']
          ?.toString()
          .split(' : ')
          .first;
      if (method == 'lookup' &&
          const {
            'INVALID_ID_TOKEN',
            'USER_NOT_FOUND',
            'USER_DISABLED',
          }.contains(code)) {
        throw BusinessException(
          code == 'USER_DISABLED'
              ? 'This account is disabled. Contact your studio owner.'
              : 'Your session has expired. Sign in again.',
        );
      }
      throw BusinessException(switch (code) {
        'EMAIL_EXISTS' => 'An account with this email already exists.',
        'WEAK_PASSWORD' => 'Choose a password with at least six characters.',
        'TOO_MANY_ATTEMPTS_TRY_LATER' =>
          'Too many attempts. Please try again later.',
        'OPERATION_NOT_ALLOWED' =>
          'Email and password sign-in needs to be enabled for this project.',
        'USER_DISABLED' =>
          'This account is disabled. Contact your studio owner.',
        _ =>
          'Sign-in could not be completed. Check your details and try again.',
      });
    }
    return result;
  }

  Future<void> _accept(Map<String, dynamic> result) async {
    _idToken = result['idToken'] as String;
    _refreshToken = result['refreshToken'] as String;
    userId = result['localId'] as String;
    email = result['email'] as String?;
    _expiresAt = DateTime.now().add(
      Duration(seconds: int.parse(result['expiresIn'].toString())),
    );
    try {
      await reloadProfile();
      await sessionStore.writeRefreshToken(_refreshToken!);
    } catch (_) {
      signOut();
      rethrow;
    }
  }

  Future<bool> restoreSession() async {
    final stored = await sessionStore.readRefreshToken();
    if (stored == null || stored.isEmpty) return false;
    _refreshToken = stored;
    try {
      await _refresh();
      await reloadProfile();
      return true;
    } on _SessionRejectedException {
      return false;
    } on BusinessException catch (error) {
      if (error.message == 'Your session has expired. Sign in again.' ||
          error.message ==
              'This account is disabled. Contact your studio owner.') {
        signOut();
        return false;
      }
      _idToken = null;
      _expiresAt = DateTime(1970);
      rethrow;
    } catch (_) {
      _idToken = null;
      _expiresAt = DateTime(1970);
      throw const BusinessException(
        'Could not verify your saved session. Check your connection and try again.',
      );
    }
  }

  Future<void> signIn(String email, String password) async => _accept(
    await _auth('signInWithPassword', {
      'email': email.trim(),
      'password': password,
      'returnSecureToken': true,
    }),
  );
  Future<void> signUp(String email, String password) async => _accept(
    await _auth('signUp', {
      'email': email.trim(),
      'password': password,
      'returnSecureToken': true,
    }),
  );
  Future<void> reloadProfile() async {
    final result = await _auth('lookup', {'idToken': await token()});
    final profile = (result['users'] as List).first as Map;
    userId = (profile['localId'] as String?) ?? userId;
    emailVerified = profile['emailVerified'] == true;
    email = profile['email'] as String?;
    notifyListeners();
  }

  Future<void> sendVerification() async {
    await _auth('sendOobCode', {
      'requestType': 'VERIFY_EMAIL',
      'idToken': await token(),
    });
  }

  Future<void> resetPassword(String email) async {
    await _auth('sendOobCode', {
      'requestType': 'PASSWORD_RESET',
      'email': email.trim(),
    });
  }

  Future<String> token({bool forceRefresh = false}) async {
    if (!signedIn) throw const BusinessException('Sign in to continue.');
    if (!forceRefresh &&
        DateTime.now().add(const Duration(minutes: 1)).isBefore(_expiresAt)) {
      return _idToken!;
    }
    if (_refreshing != null) return _refreshing!;
    final future = _refresh();
    _refreshing = future;
    try {
      return await future;
    } finally {
      _refreshing = null;
    }
  }

  Future<String> _refresh() async {
    final uri = Uri.parse(
      config.tokenUrl,
    ).replace(queryParameters: {'key': config.firebaseApiKey});
    final http.Response response;
    try {
      response = await client
          .post(
            uri,
            body: {
              'grant_type': 'refresh_token',
              'refresh_token': _refreshToken!,
            },
          )
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const BusinessException(
        'Could not verify your saved session. Check your connection and try again.',
      );
    }
    if (response.statusCode == 408 ||
        response.statusCode == 429 ||
        response.statusCode >= 500) {
      throw const BusinessException(
        'Could not verify your saved session. Please try again.',
      );
    }
    if (response.statusCode >= 400) {
      signOut();
      throw const _SessionRejectedException(
        'Your session has expired. Sign in again.',
      );
    }
    final value = jsonDecode(response.body) as Map<String, dynamic>;
    _idToken = value['id_token'] as String;
    _refreshToken = value['refresh_token'] as String;
    userId = (value['user_id'] as String?) ?? userId;
    _expiresAt = DateTime.now().add(
      Duration(seconds: int.parse(value['expires_in'].toString())),
    );
    await sessionStore.writeRefreshToken(_refreshToken!);
    return _idToken!;
  }

  void signOut() {
    _idToken = null;
    _refreshToken = null;
    userId = null;
    email = null;
    emailVerified = false;
    _expiresAt = DateTime(1970);
    unawaited(sessionStore.clear());
    notifyListeners();
  }

  @override
  void dispose() {
    client.close();
    super.dispose();
  }
}
