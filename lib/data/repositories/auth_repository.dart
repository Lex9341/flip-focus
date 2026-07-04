import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../network/api_client.dart';
import '../network/token_store.dart';

class AuthResult {
  const AuthResult.success() : errorMessage = null;
  const AuthResult.failure(String message) : errorMessage = message;

  final String? errorMessage;
  bool get isSuccess => errorMessage == null;
}

/// Accounts are additive: the app works fully offline without ever calling
/// initialize()/register()/login(). This only talks to the network when the
/// user explicitly opts in from the Account screen.
class AuthRepository extends ChangeNotifier {
  AuthRepository({ApiClient? apiClient, TokenStore? tokenStore})
    : _apiClient = apiClient ?? ApiClient.instance,
      _tokenStore = tokenStore ?? TokenStore.instance;

  static final instance = AuthRepository();

  final ApiClient _apiClient;
  final TokenStore _tokenStore;

  bool isSignedIn = false;
  String? currentEmail;

  Future<void> initialize() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    currentEmail = await _tokenStore.readEmail();
    isSignedIn = refreshToken != null;
    notifyListeners();
  }

  Future<AuthResult> register(String email, String password) =>
      _submit('/v1/auth/register', email, password);

  Future<AuthResult> login(String email, String password) =>
      _submit('/v1/auth/login', email, password);

  Future<AuthResult> _submit(String path, String email, String password) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        path,
        data: {'email': email, 'password': password},
      );
      final data = response.data!;
      final user = data['user'] as Map<String, dynamic>;
      await _tokenStore.save(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
        email: user['email'] as String,
      );
      currentEmail = user['email'] as String;
      isSignedIn = true;
      notifyListeners();
      return const AuthResult.success();
    } on DioException catch (error) {
      return AuthResult.failure(_errorMessage(error));
    }
  }

  /// Permanently deletes the account and all its server-side data. Local
  /// session history on this device is untouched (that's a separate,
  /// explicit action via the History screen).
  Future<AuthResult> deleteAccount(String password) async {
    try {
      await _apiClient.dio.delete<void>(
        '/v1/account',
        data: {'password': password},
      );
      await _tokenStore.clear();
      isSignedIn = false;
      currentEmail = null;
      notifyListeners();
      return const AuthResult.success();
    } on DioException catch (error) {
      return AuthResult.failure(_errorMessage(error));
    }
  }

  Future<void> signOut() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    await _tokenStore.clear();
    isSignedIn = false;
    currentEmail = null;
    notifyListeners();
    if (refreshToken == null) return;
    try {
      await _apiClient.dio.post<void>(
        '/v1/auth/logout',
        data: {'refreshToken': refreshToken},
      );
    } on Object {
      // Best-effort: local sign-out already happened either way.
    }
  }

  String _errorMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['error'] is String) return data['error'] as String;
    return 'Network error. Check your connection and try again.';
  }
}
