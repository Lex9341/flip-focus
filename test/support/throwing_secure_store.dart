import 'package:flip_focus/data/network/token_store.dart';

/// Simulates a platform keyring that is locked/unavailable (e.g. Linux
/// libsecret with no unlocked login keyring), which throws on every call.
class ThrowingSecureStore implements SecureKeyValueStore {
  @override
  Future<String?> read(String key) async =>
      throw Exception('KeyringLocked');

  @override
  Future<void> write(String key, String value) async =>
      throw Exception('KeyringLocked');

  @override
  Future<void> delete(String key) async => throw Exception('KeyringLocked');
}
