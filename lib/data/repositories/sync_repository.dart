import '../models/focus_session.dart';
import '../models/timer_session.dart';
import '../network/api_client.dart';
import '../network/token_store.dart';
import 'session_repository.dart';

const _timerCollection = 'timer_sessions';
const _focusCollection = 'focus_sessions';

String _collectionFor(SessionType type) =>
    type == SessionType.focus ? _focusCollection : _timerCollection;

/// Best-effort mirror of local sessions to platform-server's generic
/// `/v1/data/:collection` sync store when signed in. Every method here
/// swallows its own failures: the local save/delete already succeeded and
/// remains the source of truth offline, so a sync failure is not surfaced to
/// the user - it's simply retried on the next [syncAfterSignIn] call.
class SyncRepository {
  SyncRepository({
    ApiClient? apiClient,
    TokenStore? tokenStore,
    SessionRepository? sessionRepository,
  }) : _apiClient = apiClient ?? ApiClient.instance,
       _tokenStore = tokenStore ?? TokenStore.instance,
       _sessionRepository = sessionRepository ?? SessionRepository.instance;

  static final instance = SyncRepository();

  final ApiClient _apiClient;
  final TokenStore _tokenStore;
  final SessionRepository _sessionRepository;

  Future<bool> get _isSignedIn async =>
      (await _tokenStore.readRefreshToken()) != null;

  /// Call once right after a successful sign-in/register: uploads existing
  /// local history, then pulls down and merges anything only on the server
  /// (e.g. sessions from another device already using this account).
  Future<void> syncAfterSignIn() async {
    try {
      final timers = await _sessionRepository.getTimerSessions();
      final focuses = await _sessionRepository.getFocusSessions();
      await _apiClient.dio.post<void>(
        '/v1/data/$_timerCollection/bulk',
        data: {'items': timers.map((s) => s.toJson()).toList()},
      );
      await _apiClient.dio.post<void>(
        '/v1/data/$_focusCollection/bulk',
        data: {'items': focuses.map((s) => s.toJson()).toList()},
      );
      await _pullAndMerge();
    } on Object {
      // Best-effort; local data is unaffected either way.
    }
  }

  Future<void> pushTimerSession(TimerSession session) async {
    if (!await _isSignedIn) return;
    try {
      await _apiClient.dio.post<void>(
        '/v1/data/$_timerCollection',
        data: session.toJson(),
      );
    } on Object {
      // Best-effort; will be retried by the next syncAfterSignIn.
    }
  }

  Future<void> pushFocusSession(FocusSession session) async {
    if (!await _isSignedIn) return;
    try {
      await _apiClient.dio.post<void>(
        '/v1/data/$_focusCollection',
        data: session.toJson(),
      );
    } on Object {
      // Best-effort; will be retried by the next syncAfterSignIn.
    }
  }

  Future<void> pushDeletedSession(String id, SessionType type) async {
    if (!await _isSignedIn) return;
    try {
      await _apiClient.dio.delete<void>('/v1/data/${_collectionFor(type)}/$id');
    } on Object {
      // Best-effort; will be retried by the next syncAfterSignIn.
    }
  }

  Future<void> _pullAndMerge() async {
    final localTimerIds = (await _sessionRepository.getTimerSessions())
        .map((s) => s.id)
        .toSet();
    final localFocusIds = (await _sessionRepository.getFocusSessions())
        .map((s) => s.id)
        .toSet();

    final timerRecords = await _fetchRecords(_timerCollection);
    for (final json in timerRecords) {
      if (localTimerIds.contains(json['id'])) continue;
      await _sessionRepository.saveTimerSession(
        TimerSession.fromJson(json),
        mirrorToServer: false,
      );
    }

    final focusRecords = await _fetchRecords(_focusCollection);
    for (final json in focusRecords) {
      if (localFocusIds.contains(json['id'])) continue;
      await _sessionRepository.saveFocusSession(
        FocusSession.fromJson(json),
        mirrorToServer: false,
      );
    }
  }

  Future<List<Map<String, dynamic>>> _fetchRecords(String collection) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/v1/data/$collection',
    );
    return (response.data!['records'] as List).cast<Map<String, dynamic>>();
  }
}
