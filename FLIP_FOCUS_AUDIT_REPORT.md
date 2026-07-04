# Flip Focus Audit Report

## 1. Executive Summary

Overall status: Flip Focus is a working local-first Flutter focus timer with real timer sessions, focus/break cycles, local history, statistics, theme/language/settings persistence, and in-app privacy text.

Can this be shared with testers now? Yes, for a local beta/test build, with clear notes that account, VIP, cloud sync, and payments are not implemented.

Can this be released publicly now? No. Main blockers are release metadata polish, external/legal privacy policy, placeholder account/VIP positioning, incomplete release docs, and missing deeper QA around lifecycle/device behavior.

Main blockers:

- Android application ID still has a generated TODO and uses `com.FlipFocus.Akiro` in `android/app/build.gradle.kts`.
- No root `CHANGELOG` or `LICENSE` file was found.
- Web/macOS metadata still uses `flip_focus` / "A new Flutter project." in `web/manifest.json` and `macos/Runner/Configs/AppInfo.xcconfig`.
- Account/social login and VIP are placeholders. They are mostly labeled as preview/future, but should be kept out of any monetized release flow until real auth/payments exist.
- Storage has no migration/corruption handling for persisted JSON session lists.

Risk level: Medium.

## 2. Stack Detected

| Area             | Result |
| ---------------- | ------ |
| Framework        | Flutter |
| Language         | Dart |
| Package Manager  | Flutter pub / `pubspec.yaml` |
| Entry Point      | `lib/main.dart`, running `FlipFocusApp` from `lib/app.dart` |
| Platforms        | Android, iOS, Linux, macOS, web, Windows folders are present |
| State Management | `ChangeNotifier`, `ListenableBuilder`, singleton repositories/controllers |
| Storage          | `shared_preferences`; session JSON string lists and settings key/value pairs |
| Test Command     | `flutter test` |
| Build Command    | `flutter build linux`; `flutter build apk` |

## 3. Project Structure

| Path | Purpose | Notes |
| ---- | ------- | ----- |
| `lib/main.dart` | App startup | Initializes `AppPreferencesRepository` before `runApp`. |
| `lib/app.dart` | Root `MaterialApp` | Applies theme, locale, generated localizations, and `AppShell`. |
| `lib/core/routing/app_shell.dart` | Main tab shell | Four `NavigationBar` tabs: Home, Focus, Stats, Account. |
| `lib/core/l10n/l10n.dart` and `lib/l10n/*.arb` | Localization | English and Russian ARB files; generated localization files exist. |
| `lib/core/theme/app_theme.dart` | Theme definitions | Dark grey, soft light, clean grey themes. |
| `lib/core/widgets/*` | Shared UI widgets | Cards, buttons, responsive scaffold, section title. |
| `lib/features/home/screens/home_screen.dart` | Normal timer home | Presets, custom timer dialog, start, recent sessions. |
| `lib/features/timer/*` | Normal countdown timer | Fullscreen timer and `CountdownController`. |
| `lib/features/focus/*` | Focus/break cycles | Plan screen, fullscreen cycle timer, `FocusTimerController`. |
| `lib/features/stats/screens/stats_screen.dart` | Statistics UI | Today/week/month/all-time, best day, average, session count, partial count, recent sessions. |
| `lib/features/account/screens/account_screen.dart` | Account UI | Free plan, VIP preview, themes/settings navigation, sign-in preview buttons. |
| `lib/features/settings/screens/*` | Settings and privacy | Language, sound, vibration, keep-awake, local privacy policy page. |
| `lib/features/themes/*` | Theme selection | Three real themes plus locked VIP theme collection placeholder. |
| `lib/data/models/*` | Session data models | Timer and focus session serialization. |
| `lib/data/repositories/*` | Preferences and sessions | Business/storage coordination via `ChangeNotifier`. |
| `lib/data/local/session_local_storage.dart` | Local session storage | `SharedPreferences` string-list persistence. |
| `lib/data/services/*` | Platform services | Wakelock, system sound, haptic feedback wrappers. |
| `test/*` | Automated tests | 12 passing tests across timers, models, storage, preferences, localization/navigation. |

## 4. Command Results

| Command | Result | Notes |
| ------- | ------ | ----- |
| `flutter pub get` | Passed | Dependencies resolved. Reported newer incompatible versions for `intl`, `package_info_plus`, `test_api`, and `xml`. |
| `flutter analyze` | Passed | `No issues found!` |
| `flutter test` | Passed | 12 tests passed. |
| `flutter build linux` | Passed | Built `build/linux/x64/release/bundle/flip_focus`. |
| `flutter build apk` | Passed | Built `build/app/outputs/flutter-apk/app-release.apk` at 51.4 MB. Warning: `package_info_plus` and `wakelock_plus` use plugin-applied Kotlin Gradle Plugin; future Flutter versions may require plugin migration. |
| `git status --short` | Failed | Not a git repository at `/home/akai/Projects/Flip_Focus`; no tracked/untracked distinction available. |

## 5. Feature Status Matrix

| Feature | Status | Evidence | What is missing |
| ------- | ------ | -------- | --------------- |
| Home screen | ✅ Implemented | `HomeScreen` in `lib/features/home/screens/home_screen.dart`; tested in `test/widget_test.dart`. | More onboarding/help could be added later. |
| Focus screen | ✅ Implemented | `FocusScreen` and `FullscreenFocusScreen`. | Manual device QA still needed. |
| Stats screen | ✅ Implemented | `StatsScreen` loads `SessionRepository.getStatistics()`. | No charts, streak, export, or separate focus/timer filters. |
| Account screen | 🟡 Partially implemented | `AccountScreen` exists with free plan and sign-in preview. | No real account system. |
| Normal timer | ✅ Implemented | `CountdownController` and `FullscreenTimerScreen`. | No autosave on process kill. |
| Preset timer | ✅ Implemented | `AppConstants.quickMinutes = [5, 10, 15, 30, 60]`. | Default 25 minutes is not one of the visible chips. |
| Custom timer | ✅ Implemented | Home custom dialog accepts 1-1440 minutes. | No inline validation message for invalid input. |
| Start | ✅ Implemented | Home and Focus start buttons push fullscreen timer screens. | None found. |
| Pause | ✅ Implemented | Fullscreen screens expose pause through overlay controls. | Control is hidden until tap. |
| Resume | ✅ Implemented | Same overlay toggles resume. | None found. |
| Clear | ✅ Implemented | `_clear()` pauses, saves partial session, and pops. | Label means "finish/clear" and saves a partial record; product wording may need clarification. |
| Full session saving | ✅ Implemented | `onFinished` saves `TimerSession` or `FocusSession` with `isFinished: true`. | No duplicate-session repair if storage is corrupted. |
| Partial session saving | ✅ Implemented | `_clear()` saves `isFinished: false` with elapsed completed seconds. | Not saved if app process is killed before clear/back/finish. |
| Focus/break cycles | ✅ Implemented | `FocusTimerController` advances `FocusPhase.focus` / `FocusPhase.breakTime`; tested. | No configurable zero break in UI because minimum break is 1 minute. |
| Break excluded from useful time | ✅ Implemented | `_consume()` only increments `_focusCompleted` during focus; test verifies 20 focus seconds over focus+break elapsed. | Stats UI does not separately display break time. |
| Session history | ✅ Implemented | Home recent sessions and Stats latest sessions use `getLatestSessions`. | No full history page, search, delete, or export. |
| Statistics | ✅ Implemented | Today/week/month/all-time/best day/average/session/partial metrics. | Best streak not implemented; week is rolling last 7 days, not calendar week. |
| Local storage | ✅ Implemented | `SessionLocalStorage` stores JSON in SharedPreferences keys `timer_sessions_v1` and `focus_sessions_v1`. | No migration, pruning, validation, or corruption handling. |
| Theme switching | ✅ Implemented | `ThemesScreen` calls `ThemeController.instance.select`. | Only three free themes. |
| Theme persistence | ✅ Implemented | `AppPreferencesRepository._themeKey = 'app_theme'`; tested. | Invalid stored theme silently falls back to dark grey. |
| Russian language | ✅ Implemented | `lib/l10n/app_ru.arb`; widget test verifies Russian UI/privacy text. | Provider brand names remain hardcoded in Account screen. |
| English language | ✅ Implemented | `lib/l10n/app_en.arb`. | None found. |
| Language persistence | ✅ Implemented | `_languageKey = 'language'`; tested. | No explicit localization test for every screen/string. |
| Privacy page | ✅ Implemented | `PrivacyPolicyScreen` linked from Settings. | No external/web privacy policy file found. |
| Privacy policy text | ✅ Implemented | ARB strings explain local storage, no account/backend, future features. | Should mention sound/vibration/wakelock behavior and crash/analytics absence more explicitly for store release. |
| Sound setting | ✅ Implemented | `SettingsScreen` switch persists `soundEnabled`. | Only completion alert; no test using platform channel behavior. |
| Real sound behavior | 🟡 Partially implemented | `FeedbackService.notifyTimerCompleted()` calls `SystemSound.play` when enabled. | Best-effort only; unsupported platform failures are swallowed. |
| Vibration setting | ✅ Implemented | Setting persists `vibrationEnabled`. | No device-level integration test. |
| Real vibration behavior | 🟡 Partially implemented | `FeedbackService` calls `HapticFeedback.vibrate` when enabled. | Platform support varies; unsupported failures are swallowed. |
| Keep-screen-awake setting | ✅ Implemented | Setting persists `keepScreenAwakeEnabled`. | No device-level verification in automated tests. |
| Real keep-screen-awake behavior | 🟡 Partially implemented | `ScreenAwakeService` calls `WakelockPlus.enable/disable`. | Best-effort; failures swallowed by design. |
| Google login | ❌ Missing | Account button calls `_placeholder()` snack bar. | Real auth integration. |
| Apple login | ❌ Missing | Same placeholder path. | Real auth integration. |
| Facebook login | ❌ Missing | Same placeholder path. | Real auth integration. |
| Telegram login | ❌ Missing | Same placeholder path. | Real auth integration. |
| VIP section | 🟡 Partially implemented | Account shows VIP card with "Coming later"; Themes has locked VIP collection. | No entitlements or premium features. |
| VIP themes | ❌ Missing | Only locked placeholder card in `ThemesScreen`. | Real purchasable/unlockable themes. |
| Real payments | ❌ Missing | No payment dependency or payment code found. | Payment provider, legal copy, receipt validation. |
| Google Play Billing | ❌ Missing | No `in_app_purchase`/billing dependency; no billing code. | Billing integration. |
| Cloud sync | ❌ Missing | README and privacy text say no backend/cloud sync. | Backend/sync design. |
| Backend | ❌ Missing | No network/backend dependencies found. | Server/API if product requires it. |
| Responsive UI | 🟡 Partially implemented | `ResponsiveScaffold` constrains content to 680 px and screens use `ListView`, `Wrap`, `FittedBox`. | No automated golden/responsive tests; main navigation remains bottom bar on desktop. |
| Tests | ✅ Implemented | 12 tests pass. | Missing deeper lifecycle, integration, responsive, and platform-service tests. |
| Release build | ✅ Implemented | Linux and APK release builds pass. | Android KGP future warning; metadata cleanup needed. |
| README | ✅ Implemented | `README.md` exists. | Brief; not a full release README. |
| CHANGELOG | ❌ Missing | No `CHANGELOG*` found. | Add release history. |
| LICENSE | ❌ Missing | No `LICENSE*` found. | Add license before public release. |

## 6. What Works Now

- App launches through `FlipFocusApp` with four main tabs.
- Normal countdown timer supports preset/custom durations, start, pause, resume, clear, completion, and partial/full local saving.
- Focus mode supports configurable focus length, break length, cycles, pause/resume/clear, completion saving, and break exclusion from focus time.
- Recent session history appears on Home and Stats.
- Statistics compute today, rolling week, month, all-time, best day, average per active day, total sessions, and partial sessions.
- Settings persist theme, language, sound, vibration, and keep-screen-awake preferences.
- English and Russian localization are wired into the app.
- In-app privacy policy page exists and says the current version is local-only.
- Completion feedback uses system sound and haptic vibration when enabled.
- Keep-screen-awake uses `wakelock_plus` during fullscreen timers when enabled.
- `flutter analyze`, `flutter test`, `flutter build linux`, and `flutter build apk` passed.

## 7. What Is Partially Implemented

Feature: Account

- What works: Account screen, free plan display, settings/themes navigation, sign-in buttons, future-feature snack bar.
- What does not work: Real login, account identity, backend profile, sync.
- Evidence: `lib/features/account/screens/account_screen.dart` calls `_placeholder()` for every provider.
- Suggested fix direction: Either remove sign-in buttons for v0.1 or keep them clearly disabled/non-actionable until real auth exists.

Feature: VIP

- What works: VIP card and locked VIP theme collection are visible as future/locked.
- What does not work: Entitlements, purchases, unlocking, VIP-only content.
- Evidence: `vipDescription`, `futureVersionReserved`, and `locked` strings; no payment/billing dependencies.
- Suggested fix direction: For public release, mark as "Coming later" everywhere or hide until payment implementation and policy/legal flow exist.

Feature: Sound/vibration/keep-awake platform behavior

- What works: Settings persist and services call Flutter platform APIs.
- What does not work: Guaranteed behavior on every platform is not proven; failures are intentionally swallowed.
- Evidence: `FeedbackService._safeCall()` and `ScreenAwakeService` `try/catch` blocks.
- Suggested fix direction: Add manual device QA and, where possible, platform-channel/service abstraction tests.

Feature: Responsive layout

- What works: A shared max-width `ResponsiveScaffold`, scrollable screens, `Wrap` metrics/chips, and `FittedBox` timer text.
- What does not work: No verified screenshots/golden tests; desktop UX still uses mobile-style bottom navigation.
- Evidence: `lib/core/widgets/responsive_scaffold.dart`; no responsive/golden test files.
- Suggested fix direction: Add automated widget size tests and manual screenshots at 320 px, phone, tablet, desktop widths.

## 8. What Is Missing

### Critical before public release

- Root `LICENSE`.
- Root `CHANGELOG`.
- Public/external privacy policy suitable for store listing.
- Final application IDs/package names for all target platforms.
- Clear removal or stronger disabling of fake account/payment-adjacent UI.
- Storage resilience for malformed/corrupt `SharedPreferences` session JSON.
- Store metadata cleanup: web manifest name/description and macOS product name.

### Important before beta testing

- Manual device QA for background/foreground timers, wakelock, sound, vibration, and small-screen layouts.
- Full session history page or clearer limit that Home shows only latest 3 and Stats latest 10.
- More tests for app lifecycle and fullscreen timer screen save behavior.
- Validation/error UX for invalid custom timer input.
- Clarify "Clear" because it actually saves a partial session.

### Nice to have later

- Calendar week/month views, charts, categories, streaks, export/import.
- Cloud sync/backend/accounts after privacy policy and auth design are ready.
- Real VIP themes after payments and entitlement validation.
- Social/habit features.

## 9. Broken or Risky Parts

Problem: Android application ID is not clearly release-final.

- Evidence: `android/app/build.gradle.kts` has TODO comment and `applicationId = "com.FlipFocus.Akiro"`, while namespace is `com.flipfocus.flip_focus`.
- Why it matters: Store identity is hard to change later and uppercase/personal naming looks unpolished.
- Suggested fix direction: Pick final lowercase reverse-DNS ID before public release.

Problem: Session storage can fail hard on corrupted JSON or schema drift.

- Evidence: `SessionLocalStorage.read()` directly `jsonDecode`s every stored string and model factories cast required fields without guards.
- Why it matters: One bad stored entry can break stats/history loading.
- Suggested fix direction: Add defensive parsing, migration/version metadata, and invalid-entry quarantine/removal.

Problem: Partial sessions are saved on clear/back, not on process death.

- Evidence: `_save(isFinished: false)` is only called from `_clear()` in fullscreen timer/focus screens.
- Why it matters: A killed app during a timer loses the in-progress session.
- Suggested fix direction: Persist running session state or autosave checkpoints if product requires recovery.

Problem: Week stats are rolling seven days, not calendar week.

- Evidence: `getWeekTotal()` and `getStatistics()` use `DateTime.now().subtract(const Duration(days: 7))`.
- Why it matters: Users may expect current calendar week.
- Suggested fix direction: Decide and label "Last 7 days" or switch to calendar-week logic.

Problem: Platform service failures are invisible.

- Evidence: `FeedbackService` and `ScreenAwakeService` swallow all exceptions.
- Why it matters: Users may believe toggles work on unsupported platforms.
- Suggested fix direction: Keep best-effort behavior, but add diagnostics or platform-specific availability notes if needed.

Problem: Release signing material exists in project directory.

- Evidence: `android/key.properties` and `android/upload-keystore.jks` are present in the local tree.
- Why it matters: This is sensitive release material if committed or shared.
- Suggested fix direction: Ensure these files are ignored and never published; rotate if they were exposed.

## 10. Placeholder / Mock / Fake Feature Audit

| File | Placeholder/Mock/Fake item | Visible to user? | Risk | Action |
| ---- | -------------------------- | ---------------- | ---- | ------ |
| `lib/features/account/screens/account_screen.dart` | Google/Apple/Facebook/Telegram buttons call `_placeholder()` snack bar | Yes | Medium | Keep clearly labeled as preview or remove before public release. |
| `lib/l10n/app_en.arb` / `app_ru.arb` | "Sign in · preview", "Sign in will be available in a future version." | Yes | Low | Good disclosure; keep until real auth exists. |
| `lib/features/account/screens/account_screen.dart` | VIP card only displays future text and lock icon | Yes | Medium | Avoid implying active subscription. |
| `lib/features/themes/screens/themes_screen.dart` | Locked VIP theme collection | Yes | Medium | Keep "future version reserved" or hide. |
| `lib/l10n/app_en.arb` / `app_ru.arb` | Privacy says sign-in, VIP, cloud sync are placeholders/future features | Yes | Low | Good disclosure; update if any feature becomes real. |
| `README.md` | Says settings placeholders, no account/payment/backend/cloud | No, repository/documentation only | Low | Accurate, but README should be expanded. |
| `android/app/build.gradle.kts` | Flutter template TODO for application ID | No | Medium | Resolve before release. |
| `web/manifest.json` | `name`, `short_name`, and description still template-like | Yes for web/PWA metadata | Medium | Rename to Flip Focus and real description. |

## 11. Privacy Audit

What data is stored locally?

- Timer sessions under `timer_sessions_v1`: id, created/start/end timestamps, planned seconds, completed seconds, finished flag, session type.
- Focus sessions under `focus_sessions_v1`: id, created/end timestamps, focus seconds, break seconds, planned/completed cycles, total focus completed seconds, finished flag.
- Preferences: theme, sound enabled, vibration enabled, keep-screen-awake enabled, language.

Is anything sent to the internet?

- No app network/client dependencies were found in `pubspec.yaml` or `lib`.
- Android release manifest does not declare `INTERNET`.
- Android debug/profile manifests declare `INTERNET` for Flutter tooling only.

Are accounts real or fake?

- Not real. Account/social buttons are placeholders and show a future-version snack bar.

Are payments real or fake?

- Not real. No billing/payment dependency or code was found.

Is a privacy policy needed?

- Yes for public distribution. The in-app page is a good start, but stores usually need an external URL/page.

What exactly should the privacy policy mention?

- Local-only storage of sessions and settings.
- No account requirement in current version.
- No backend/cloud sync in current version.
- No payments/VIP entitlement processing in current version.
- No analytics or crash reporting currently observed.
- Sound, vibration, and wakelock are local device APIs.
- Data deletion behavior, for example uninstalling app clears local data unless platform backups restore it.
- Future changes if accounts, payments, sync, analytics, or crash reporting are added.

## 12. Timer Logic Audit

How timer logic currently works:

- `CountdownController` stores planned duration, active started timestamp, accumulated active duration, expected end time, running/finished flags, and uses wall-clock synchronization.
- It does not rely only on periodic tick count; `synchronize()` compares current time to `expectedEndAt`.
- Remaining seconds are clamped at zero and rounded up to the next second.

Where timer state is stored:

- Runtime timer state is in the fullscreen screen's controller instance.
- Completed/cleared sessions are persisted through `SessionRepository` into `SharedPreferences`.
- In-progress timer state is not persisted for process death recovery.

How focus/break cycles work:

- `FocusTimerController` starts in `FocusPhase.focus`.
- It consumes elapsed wall-clock time in a loop, advances from focus to break, and from break to focus.
- `cyclesCompleted` increments when a focus phase ends.
- When `cyclesCompleted >= cyclesPlanned`, it marks finished and calls `onFinished` once.

Whether partial sessions are saved correctly:

- Yes when user taps Clear or navigates back from fullscreen: `_clear()` pauses and saves `isFinished: false`.
- Not guaranteed if the process is killed without clear/back/finish.

Whether break time is excluded correctly:

- Yes. `_focusCompleted` increments only when `phase == FocusPhase.focus`.
- `test/timer_controllers_test.dart` verifies 25 elapsed seconds across two focus cycles and one break produces 20 focus seconds.

Edge cases found:

- Timer does not go negative in controller getters.
- Pause/resume excludes paused wall-clock time in `CountdownController`.
- Background/resume is addressed by `WidgetsBindingObserver.didChangeAppLifecycleState()` calling `synchronize()`.
- Long sessions are bounded in custom timer UI to 1440 minutes; focus screen bounds focus to 120 minutes, breaks to 30 minutes, cycles to 12.
- Statistics will include any valid persisted completed seconds, but malformed stored JSON can break reads.

## 13. Test Coverage Audit

| Area | Covered by tests? | Evidence | Missing tests |
| ---- | ----------------- | -------- | ------------- |
| Unit tests | Yes | `test/timer_controllers_test.dart`, `test/models_test.dart`, `test/session_repository_test.dart`, `test/app_preferences_repository_test.dart`. | More edge cases for invalid storage and date boundaries. |
| Widget tests | Yes | `test/widget_test.dart` launches app and navigates Account -> Settings -> Privacy. | Timer fullscreen interaction tests, theme screen tests, stats UI with seeded data. |
| Timer tests | Yes | Completion once, partial clear elapsed time, pause/resume, focus break exclusion. | Lifecycle observer tests and save behavior from screens. |
| Storage tests | Yes | Repository aggregation and preferences persistence. | Corrupted JSON, migration/versioning, large history. |
| Stats tests | Partial | Repository aggregation checks total/today/session/partial. | Week/month boundaries, best day, average, rolling-vs-calendar expectation. |
| Settings persistence tests | Yes | Preferences survive repository recreation. | UI-level toggles for every setting. |
| Localization tests | Yes | English navigation, Russian navigation/privacy, language picker. | Exhaustive ARB coverage and all screens. |
| Navigation tests | Partial | Main tabs and Settings/Privacy navigation. | Focus/timer navigation and Themes screen. |
| Edge case tests | Partial | Pause/resume and background elapsed in controllers. | Process kill, malformed storage, very long histories, platform-service failures. |

Existing test count: 12 passed.

## 14. Release Readiness Checklist

- [x] App name is correct
- [ ] Package ID is correct
- [x] Version is configured
- [x] App icon exists
- [x] Privacy policy exists
- [x] README exists
- [ ] CHANGELOG exists
- [ ] LICENSE exists
- [ ] No mock data in production UI
- [x] No fake login presented as real
- [x] No fake payment presented as real
- [x] Theme persists after restart
- [x] Language persists after restart
- [x] Sound setting works or is clearly disabled
- [x] Vibration setting works or is clearly disabled
- [x] Keep-screen-awake works or is clearly disabled
- [x] Timer works reliably
- [x] Stats are accurate
- [x] Tests pass
- [x] Analyze passes
- [x] Build passes

Notes:

- "No mock data in production UI" is unchecked because account/VIP placeholders are visible, even though they are disclosed.
- "App name is correct" is checked for Android/iOS visible app name, but web/macOS metadata still needs cleanup.
- "Privacy policy exists" is checked for in-app policy only; public release still needs an external policy URL/file.

## 15. Recommended Roadmap

### v0.1.0 — Real local focus app

Minimum stable local app:

- Keep timer, focus/break cycles, local history, stats, settings persistence, and privacy page.
- Hide or strongly disable account/VIP/payment-adjacent placeholders.
- Finalize package IDs, app metadata, README, CHANGELOG, LICENSE, and external privacy policy.
- Add defensive local storage parsing.

### v0.2.0 — Better productivity app

- Improve statistics with clearer week labeling, full history, filters, and optional charts.
- Add stronger sound/vibration/keep-screen-awake device QA.
- Expand Russian/English localization coverage.
- Add export/import for local data.

### v0.3.0 — Beta-ready release

- Add integration/widget tests for fullscreen timer flows.
- Add responsive screenshot or golden coverage.
- Add release checklist automation.
- Prepare store metadata and tester-facing known limitations.
