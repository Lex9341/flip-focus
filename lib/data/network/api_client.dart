import 'package:dio/dio.dart';

import 'token_store.dart';

/// Override at build/run time with
/// `--dart-define=API_BASE_URL=http://10.0.2.2:3100` (Android emulator) or
/// your machine's LAN IP for a real device. Defaults to localhost, which is
/// correct for desktop/web dev against a locally running `platform-server`
/// (see `~/Projects/platform-server/README.md`).
const _defaultBaseUrl = 'http://localhost:3100';

/// Every request must identify which tenant project it belongs to. Set via
/// `--dart-define=PROJECT_API_KEY=<key>` using the key printed by
/// `npm run create-project -- flip-focus "Flip Focus"` in platform-server.
/// This key routes to a tenant, it is not a secret that needs hiding from a
/// distributed client binary (comparable to a Firebase/Supabase public
/// client key) - the real security boundary is the user's password + JWT.
const _defaultProjectApiKey = '';

/// Thin Dio wrapper that attaches the project key and access token to every
/// request and transparently refreshes the access token once on a 401
/// before giving up. Auth state itself lives in [TokenStore], not here, so
/// this has no dependency on AuthRepository.
class ApiClient {
  ApiClient({TokenStore? tokenStore, Dio? dio, String? baseUrl, String? projectApiKey})
    : _tokenStore = tokenStore ?? TokenStore.instance,
      baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'API_BASE_URL',
            defaultValue: _defaultBaseUrl,
          ),
      projectApiKey =
          projectApiKey ??
          const String.fromEnvironment(
            'PROJECT_API_KEY',
            defaultValue: _defaultProjectApiKey,
          ) {
    _dio =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: this.baseUrl,
            headers: {'X-Project-Key': this.projectApiKey},
          ),
        );
    _refreshDio = Dio(
      BaseOptions(
        baseUrl: this.baseUrl,
        headers: {'X-Project-Key': this.projectApiKey},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStore.readAccessToken();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (error, handler) async {
          final alreadyRetried = error.requestOptions.extra['ffRetried'] == true;
          if (error.response?.statusCode == 401 && !alreadyRetried) {
            if (await _refresh()) {
              final options = error.requestOptions..extra['ffRetried'] = true;
              final token = await _tokenStore.readAccessToken();
              if (token != null) {
                options.headers['Authorization'] = 'Bearer $token';
              }
              try {
                handler.resolve(await _dio.fetch(options));
                return;
              } on Object {
                // Fall through and surface the original error below.
              }
            } else {
              await _tokenStore.clear();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  static final instance = ApiClient();

  final String baseUrl;
  final String projectApiKey;
  final TokenStore _tokenStore;
  late final Dio _dio;
  late final Dio _refreshDio;

  Dio get dio => _dio;

  Future<bool> _refresh() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null) return false;
    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/v1/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data!;
      await _tokenStore.saveAccessToken(data['accessToken'] as String);
      await _tokenStore.saveRefreshToken(data['refreshToken'] as String);
      return true;
    } on Object {
      return false;
    }
  }
}
