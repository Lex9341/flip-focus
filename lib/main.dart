import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/app_preferences_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/billing_repository.dart';
import 'data/repositories/session_repository.dart';
import 'data/repositories/sync_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferencesRepository.instance.initialize();
  await AuthRepository.instance.initialize();
  _wireSessionSync();
  unawaited(BillingRepository.instance.initialize());
  runApp(const FlipFocusApp());
}

/// Local saves/deletes always happen first and never wait on the network;
/// this only mirrors them to the backend, best-effort, when signed in.
void _wireSessionSync() {
  final sessions = SessionRepository.instance;
  final sync = SyncRepository.instance;
  sessions.onTimerSessionSaved = sync.pushTimerSession;
  sessions.onFocusSessionSaved = sync.pushFocusSession;
  sessions.onSessionDeleted = sync.pushDeletedSession;
}
