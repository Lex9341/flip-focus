import 'dart:convert';

import 'package:flip_focus/app.dart';
import 'package:flip_focus/data/local/session_local_storage.dart';
import 'package:flip_focus/data/models/timer_session.dart';
import 'package:flip_focus/data/repositories/app_preferences_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      SessionLocalStorage.timerKey: [
        jsonEncode(
          TimerSession(
            id: 'history-1',
            createdAt: now,
            startedAt: now,
            endedAt: now,
            plannedSeconds: 600,
            completedSeconds: 600,
            isFinished: true,
            sessionType: SessionType.timer,
          ).toJson(),
        ),
      ],
    });
    await AppPreferencesRepository.instance.initialize();
    await AppPreferencesRepository.instance.setLanguage('en');
  });

  testWidgets('History screen deletes all sessions and shows empty state', (
    tester,
  ) async {
    await tester.pumpWidget(const FlipFocusApp());
    await tester.pumpAndSettle();

    await _tapDestination(tester, 2);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('View all'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_sweep_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(
      find.text('No sessions yet. Finished and stopped sessions appear here.'),
      findsOneWidget,
    );
  });
}

Future<void> _tapDestination(WidgetTester tester, int index) async {
  final navigationBar = find.byType(NavigationBar);
  final topLeft = tester.getTopLeft(navigationBar);
  final size = tester.getSize(navigationBar);
  await tester.tapAt(
    topLeft + Offset(size.width * ((index + 0.5) / 4), size.height / 2),
  );
}
