import 'package:dio/dio.dart';
import 'package:flip_focus/data/network/api_client.dart';
import 'package:flip_focus/data/network/token_store.dart';
import 'package:flip_focus/data/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_dio_adapter.dart';
import 'support/throwing_secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TokenStore with an unavailable/locked platform keyring', () {
    test('reads return null instead of throwing', () async {
      final store = TokenStore(storage: ThrowingSecureStore());

      expect(await store.readAccessToken(), isNull);
      expect(await store.readRefreshToken(), isNull);
      expect(await store.readEmail(), isNull);
    });

    test('writes and clear are silently best-effort', () async {
      final store = TokenStore(storage: ThrowingSecureStore());

      await store.save(
        accessToken: 'a',
        refreshToken: 'r',
        email: 'e@example.com',
      );
      await store.saveAccessToken('a2');
      await store.clear();
      // No exception means the failures were swallowed as documented.
    });

    test('AuthRepository.initialize does not crash app startup', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://test'))
        ..httpClientAdapter = FakeDioAdapter(
          (options) => const FakeResponse(200, {}),
        );
      final auth = AuthRepository(
        apiClient: ApiClient(dio: dio, tokenStore: TokenStore.instance),
        tokenStore: TokenStore(storage: ThrowingSecureStore()),
      );

      await auth.initialize();

      expect(auth.isSignedIn, isFalse);
    });
  });
}
