import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Narrow interface over secure key/value storage so tests can inject an
/// in-memory fake instead of exercising the platform channel behind
/// [FlutterSecureStorage].
abstract class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class _FlutterSecureKeyValueStore implements SecureKeyValueStore {
  const _FlutterSecureKeyValueStore();
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Persists auth tokens outside SharedPreferences (which is plain-text on
/// most platforms) since these are bearer credentials, not app settings.
///
/// The platform keyring behind [SecureKeyValueStore] (libsecret/D-Bus on
/// Linux, Keychain, Keystore, DPAPI, ...) can throw - most commonly on Linux
/// when the login keyring is locked or no keyring daemon is running.
/// Accounts are optional, so every method here degrades to "no stored value"
/// instead of crashing the app on startup.
class TokenStore {
  TokenStore({SecureKeyValueStore? storage})
    : _storage = storage ?? const _FlutterSecureKeyValueStore();

  static final instance = TokenStore();
  final SecureKeyValueStore _storage;

  static const _accessKey = 'ff_access_token';
  static const _refreshKey = 'ff_refresh_token';
  static const _emailKey = 'ff_account_email';

  Future<String?> readAccessToken() => _read(_accessKey);
  Future<String?> readRefreshToken() => _read(_refreshKey);
  Future<String?> readEmail() => _read(_emailKey);

  Future<void> save({
    required String accessToken,
    required String refreshToken,
    required String email,
  }) async {
    await _write(_accessKey, accessToken);
    await _write(_refreshKey, refreshToken);
    await _write(_emailKey, email);
  }

  Future<void> saveAccessToken(String accessToken) =>
      _write(_accessKey, accessToken);

  Future<void> saveRefreshToken(String refreshToken) =>
      _write(_refreshKey, refreshToken);

  Future<void> clear() async {
    await _delete(_accessKey);
    await _delete(_refreshKey);
    await _delete(_emailKey);
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key);
    } on Object {
      return null;
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key, value);
    } on Object {
      // Best-effort; see class comment.
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _storage.delete(key);
    } on Object {
      // Best-effort; see class comment.
    }
  }
}
