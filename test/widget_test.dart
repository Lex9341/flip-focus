import 'package:flip_focus/app.dart';
import 'package:flip_focus/data/repositories/app_preferences_repository.dart';
import 'package:flip_focus/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferencesRepository.instance.initialize();
  });

  testWidgets('app launches with four English destinations', (tester) async {
    await AppPreferencesRepository.instance.setLanguage('en');
    await tester.pumpWidget(const FlipFocusApp());
    await tester.pumpAndSettle();

    expect(find.text('Flip Focus'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Focus'), findsWidgets);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(
      AppLocalizations.of(tester.element(find.text('Flip Focus'))).clear,
      'Stop and save',
    );

    await _tapDestination(tester, 2);
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);

    await _tapDestination(tester, 3);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(TextField, 'Email'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Sign in'), findsWidgets);
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
  });

  testWidgets('Russian locale translates navigation and privacy policy', (
    tester,
  ) async {
    await AppPreferencesRepository.instance.setLanguage('ru');
    await tester.pumpWidget(const FlipFocusApp());
    await tester.pumpAndSettle();

    expect(find.text('Главная'), findsOneWidget);
    expect(find.text('Фокус'), findsWidgets);
    expect(find.text('Статистика'), findsOneWidget);
    expect(find.text('Аккаунт'), findsOneWidget);

    await _tapDestination(tester, 3);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('Язык'), findsOneWidget);
    expect(find.text('Политика конфиденциальности'), findsOneWidget);

    await tester.tap(find.text('Политика конфиденциальности'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Создание аккаунта необязательно. Flip Focus полностью работает и без него, в офлайн-режиме.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Платежи, подписки и покупки VIP недоступны в этой бете.'),
      findsOneWidget,
    );
    expect(
      find.text('В приложении нет аналитики или отправки отчётов о сбоях.'),
      findsOneWidget,
    );
  });

  testWidgets('Settings language picker changes the app locale', (
    tester,
  ) async {
    await AppPreferencesRepository.instance.setLanguage('en');
    await tester.pumpWidget(const FlipFocusApp());
    await tester.pumpAndSettle();

    await _tapDestination(tester, 3);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();

    expect(AppPreferencesRepository.instance.language, 'ru');
    expect(find.text('Настройки'), findsOneWidget);
    expect(find.text('Язык'), findsOneWidget);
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
