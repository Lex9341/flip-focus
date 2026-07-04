// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Flip Focus';

  @override
  String get home => 'Главная';

  @override
  String get focus => 'Фокус';

  @override
  String get stats => 'Статистика';

  @override
  String get account => 'Аккаунт';

  @override
  String get themes => 'Темы';

  @override
  String get settings => 'Настройки';

  @override
  String get start => 'Начать';

  @override
  String get pause => 'Пауза';

  @override
  String get resume => 'Продолжить';

  @override
  String get clear => 'Остановить и сохранить';

  @override
  String get done => 'Готово';

  @override
  String get today => 'Сегодня';

  @override
  String get week => 'Последние 7 дней';

  @override
  String get month => 'Месяц';

  @override
  String get allTime => 'Всё время';

  @override
  String get recentSessions => 'Последние сессии';

  @override
  String get latestSessions => 'Недавние сессии';

  @override
  String get partial => 'Частично';

  @override
  String get finished => 'Завершено';

  @override
  String get completed => 'Выполнено';

  @override
  String get freePlan => 'Бесплатный план';

  @override
  String get free => 'БЕСПЛАТНО';

  @override
  String get vip => 'VIP';

  @override
  String get sound => 'Звук';

  @override
  String get vibration => 'Вибрация';

  @override
  String get keepScreenAwake => 'Не выключать экран';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get language => 'Язык';

  @override
  String get systemDefault => 'Системный язык';

  @override
  String get english => 'English';

  @override
  String get russian => 'Русский';

  @override
  String get timer => 'Таймер';

  @override
  String get breakLabel => 'Отдых';

  @override
  String get cycles => 'Циклы';

  @override
  String get chooseTimeDescription =>
      'Выберите время и полностью сосредоточьтесь на нём.';

  @override
  String get custom => 'Своё время';

  @override
  String get customTime => 'Своё время';

  @override
  String get minutesInput => 'Минуты';

  @override
  String get cancel => 'Отмена';

  @override
  String get set => 'Выбрать';

  @override
  String get completedTimeEmpty => 'Здесь появится выполненное вами время.';

  @override
  String get focusDescription =>
      'Время фокуса, за которым следует спокойный отдых.';

  @override
  String get sessionPlan => 'План сессии';

  @override
  String cycleProgress(int current, int total) {
    return 'Цикл $current из $total';
  }

  @override
  String get sessionComplete => 'Сессия завершена';

  @override
  String get focusComplete => 'Фокус завершён';

  @override
  String get statsDescription => 'Только факты о потраченном времени.';

  @override
  String get bestDay => 'Лучший день';

  @override
  String bestDayWithDate(String date) {
    return 'Лучший день · $date';
  }

  @override
  String get averagePerActiveDay => 'Среднее за активный день';

  @override
  String get sessions => 'Сессии';

  @override
  String get partialSessions => 'Частичные сессии';

  @override
  String get noSessionsYet => 'Сессий пока нет.';

  @override
  String get flipFocusUser => 'Пользователь Flip Focus';

  @override
  String get personalize => 'Персонализация';

  @override
  String get darkGrey => 'Тёмно-серая';

  @override
  String get softLight => 'Мягкая светлая';

  @override
  String get cleanGrey => 'Чистая серая';

  @override
  String get amberGold => 'Янтарно-золотая';

  @override
  String get vipThemeCollection => 'Коллекция VIP-тем';

  @override
  String get upgradeToVip => 'Открыть VIP';

  @override
  String get vipUnlocked => 'VIP открыт';

  @override
  String get vipDescriptionReal =>
      'Откройте тему «Янтарно-золотая» единоразовой покупкой.';

  @override
  String get vipUnlockedDescription =>
      'Тема «Янтарно-золотая» доступна в разделе Персонализация → Темы.';

  @override
  String get signInToUpgrade => 'Сначала войдите в аккаунт, чтобы купить VIP.';

  @override
  String get purchasePending => 'Завершаем покупку…';

  @override
  String get localDataOnly => 'Только локальные данные';

  @override
  String get privacyIntro =>
      'Эта политика описывает работу Flip Focus с данными в текущей бете.';

  @override
  String get privacyAccountsOptional =>
      'Создание аккаунта необязательно. Flip Focus полностью работает и без него, в офлайн-режиме.';

  @override
  String get privacyLocalStorage =>
      'Сессии таймера, сессии фокуса, статистика, тема, язык и настройки всегда сначала остаются на устройстве пользователя, независимо от наличия аккаунта.';

  @override
  String get privacyDataStoredOnServer =>
      'Если вы создаёте аккаунт, сервер хранит ваш адрес электронной почты, хешированный пароль (никогда не пароль в открытом виде) и историю ваших сессий таймера и фокуса.';

  @override
  String get privacyBackendSync =>
      'Сессии при входе в аккаунт синхронизируются с нашим сервером, чтобы история была доступна при входе на другом устройстве. Это происходит только после того, как вы явно создали аккаунт или вошли в него.';

  @override
  String get privacyAccountDeletion =>
      'Вы можете в любой момент навсегда удалить свой аккаунт и все данные на сервере в разделе Аккаунт → Удалить аккаунт.';

  @override
  String get privacyNoPayments =>
      'Платежи, подписки и покупки VIP недоступны в этой бете.';

  @override
  String get privacyNoAnalytics =>
      'В приложении нет аналитики или отправки отчётов о сбоях.';

  @override
  String get privacyLocalDeviceApis =>
      'Звук, вибрация и режим невыключения экрана используют локальные API устройства, если они поддерживаются.';

  @override
  String get privacyFutureFeatures =>
      'Если позже появятся платежи, аналитика или отчёты о сбоях, эту политику нужно сначала обновить.';

  @override
  String get privacyNoSale => 'Приложение не продаёт персональные данные.';

  @override
  String get privacyFutureUpdate =>
      'Локальные данные на этом устройстве можно удалить через очистку данных приложения или его удаление; это отдельно от удаления аккаунта на сервере.';

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мин',
      many: '$count мин',
      few: '$count мин',
      one: '$count мин',
      zero: '0 мин',
    );
    return '$_temp0';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ч',
      many: '$count ч',
      few: '$count ч',
      one: '$count ч',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String minutesValue(int count) {
    return '$count мин';
  }

  @override
  String get customTimeInvalid => 'Введите число от 1 до 1440.';

  @override
  String get history => 'История';

  @override
  String get viewAll => 'Показать все';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteAll => 'Удалить все';

  @override
  String get deleteSessionConfirmTitle => 'Удалить эту сессию?';

  @override
  String get deleteSessionConfirmMessage =>
      'Сессия будет удалена из локальной истории. Это действие нельзя отменить.';

  @override
  String get deleteAllConfirmTitle => 'Удалить все сессии?';

  @override
  String get deleteAllConfirmMessage =>
      'Вся локальная история таймера и фокуса будет удалена. Это действие нельзя отменить.';

  @override
  String get sessionDeleted => 'Сессия удалена';

  @override
  String get allSessionsDeleted => 'Все сессии удалены';

  @override
  String get historyEmpty =>
      'Сессий пока нет. Завершённые и остановленные сессии появятся здесь.';

  @override
  String get resumeSessionTitle => 'Продолжить сессию?';

  @override
  String get resumeSessionMessage =>
      'Flip Focus нашёл незавершённую сессию, которая не была сохранена в прошлый раз.';

  @override
  String get resumeAction => 'Продолжить';

  @override
  String get discardAction => 'Отклонить';

  @override
  String get email => 'Электронная почта';

  @override
  String get password => 'Пароль';

  @override
  String get signIn => 'Войти';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get alreadyHaveAccount => 'Уже есть аккаунт? Войти';

  @override
  String get needAccount => 'Нет аккаунта? Создать';

  @override
  String signedInAs(String email) {
    return 'Вы вошли как $email';
  }

  @override
  String get signOut => 'Выйти';

  @override
  String get accountSyncNote =>
      'Сохранённые сессии теперь будут синхронизироваться с вашим аккаунтом на всех устройствах.';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountConfirmTitle => 'Удалить ваш аккаунт?';

  @override
  String get deleteAccountConfirmMessage =>
      'Это навсегда удалит ваш аккаунт и все сессии, хранящиеся на сервере. Локальная история на этом устройстве не затрагивается, если вы отдельно не удалите её в разделе «История». Введите пароль для подтверждения.';

  @override
  String get accountDeleted => 'Аккаунт удалён.';
}
