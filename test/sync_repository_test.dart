import 'package:dio/dio.dart';
import 'package:flip_focus/data/models/timer_session.dart';
import 'package:flip_focus/data/network/api_client.dart';
import 'package:flip_focus/data/network/token_store.dart';
import 'package:flip_focus/data/repositories/session_repository.dart';
import 'package:flip_focus/data/repositories/sync_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_dio_adapter.dart';
import 'support/in_memory_secure_store.dart';

ApiClient _buildClient(FakeHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = FakeDioAdapter(handler);
  return ApiClient(dio: dio, tokenStore: TokenStore(storage: InMemorySecureStore()));
}

TimerSession _timer({String id = 't1'}) => TimerSession(
  id: id,
  createdAt: DateTime(2026, 6, 22, 9),
  startedAt: DateTime(2026, 6, 22, 9),
  endedAt: DateTime(2026, 6, 22, 9, 10),
  plannedSeconds: 600,
  completedSeconds: 600,
  isFinished: true,
  sessionType: SessionType.timer,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('push methods are no-ops when signed out (no refresh token)', () async {
    var calls = 0;
    final apiClient = _buildClient((options) {
      calls++;
      return const FakeResponse(200, {});
    });
    final signedOutStore = InMemorySecureStore();
    final sync = SyncRepository(
      apiClient: apiClient,
      tokenStore: TokenStore(storage: signedOutStore),
      sessionRepository: SessionRepository(),
    );

    await sync.pushTimerSession(_timer());

    expect(calls, 0);
  });

  test('pushTimerSession posts to /v1/data/timer_sessions when signed in', () async {
    RequestOptions? seen;
    final store = InMemorySecureStore();
    await store.write('ff_refresh_token', 'refresh-token');
    final apiClient = _buildClient((options) {
      seen = options;
      return const FakeResponse(200, {});
    });
    final sync = SyncRepository(
      apiClient: apiClient,
      tokenStore: TokenStore(storage: store),
      sessionRepository: SessionRepository(),
    );

    await sync.pushTimerSession(_timer());

    expect(seen?.path, '/v1/data/timer_sessions');
    expect((seen?.data as Map)['id'], 't1');
  });

  test('pushTimerSession swallows network failures', () async {
    final store = InMemorySecureStore();
    await store.write('ff_refresh_token', 'refresh-token');
    final apiClient = _buildClient((options) => const FakeResponse(500, {'error': 'boom'}));
    final sync = SyncRepository(
      apiClient: apiClient,
      tokenStore: TokenStore(storage: store),
      sessionRepository: SessionRepository(),
    );

    await sync.pushTimerSession(_timer());
    // No exception means the failure was swallowed as documented.
  });

  test('syncAfterSignIn uploads local history then merges server-only sessions', () async {
    final store = InMemorySecureStore();
    await store.write('ff_refresh_token', 'refresh-token');
    final localSession = SessionRepository();
    await localSession.saveTimerSession(_timer(id: 'local-1'), mirrorToServer: false);

    Map<String, dynamic>? timerBulkBody;
    final apiClient = _buildClient((options) {
      if (options.path == '/v1/data/timer_sessions/bulk') {
        timerBulkBody = options.data as Map<String, dynamic>;
        return const FakeResponse(200, {'synced': 1});
      }
      if (options.path == '/v1/data/focus_sessions/bulk') {
        return const FakeResponse(200, {'synced': 0});
      }
      if (options.path == '/v1/data/timer_sessions') {
        return FakeResponse(200, {
          'records': [
            {
              'id': 'server-only-1',
              'createdAt': '2026-06-22T09:00:00.000Z',
              'startedAt': '2026-06-22T09:00:00.000Z',
              'endedAt': '2026-06-22T09:10:00.000Z',
              'plannedSeconds': 600,
              'completedSeconds': 600,
              'isFinished': true,
              'sessionType': 'timer',
            },
          ],
        });
      }
      if (options.path == '/v1/data/focus_sessions') {
        return const FakeResponse(200, {'records': <Map<String, dynamic>>[]});
      }
      throw StateError('Unexpected path ${options.path}');
    });
    final sync = SyncRepository(
      apiClient: apiClient,
      tokenStore: TokenStore(storage: store),
      sessionRepository: localSession,
    );

    await sync.syncAfterSignIn();

    expect(timerBulkBody?['items'], hasLength(1));
    final localTimers = await localSession.getTimerSessions();
    expect(localTimers.map((s) => s.id), containsAll(['local-1', 'server-only-1']));
  });

  test('deleting a session mirrors the delete to the server when signed in', () async {
    RequestOptions? seen;
    final store = InMemorySecureStore();
    await store.write('ff_refresh_token', 'refresh-token');
    final apiClient = _buildClient((options) {
      seen = options;
      return const FakeResponse(204, null);
    });
    final sync = SyncRepository(
      apiClient: apiClient,
      tokenStore: TokenStore(storage: store),
      sessionRepository: SessionRepository(),
    );

    await sync.pushDeletedSession('t1', SessionType.timer);

    expect(seen?.method, 'DELETE');
    expect(seen?.path, '/v1/data/timer_sessions/t1');
  });
}
