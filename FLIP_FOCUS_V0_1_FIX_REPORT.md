# Flip Focus v0.1 Fix Report

## 1. Summary

Fixed the critical beta-readiness issues from `FLIP_FOCUS_AUDIT_REPORT.md`: cleaned app metadata, added beta documentation, removed sign-in-looking placeholder buttons, clarified VIP/payment unavailability, hardened corrupted local session loading, clarified timer stop behavior, relabeled rolling week stats, expanded privacy text, protected signing files with ignore rules, and added a Flip Focus beta release checklist.

Intentionally not implemented: accounts, social login, backend, cloud sync, payments, subscriptions, billing, real VIP entitlements, or fake premium behavior.

The app is safer for local/private beta testing now. It remains local-first and still uses Flutter, `ChangeNotifier`, and `SharedPreferences`.

## 2. Changed Files

| File | Change |
| ---- | ------ |
| `android/app/build.gradle.kts` | Set Android namespace and application ID to `com.flipfocus.app`; removed template application ID TODO. |
| `android/app/src/main/kotlin/com/flipfocus/app/MainActivity.kt` | Moved Android activity package to match `com.flipfocus.app`. |
| `android/app/src/main/kotlin/com/flipfocus/flip_focus/MainActivity.kt` | Removed old package path. |
| `web/manifest.json` | Replaced template name/description with Flip Focus beta metadata. |
| `macos/Runner/Configs/AppInfo.xcconfig` | Set product name to `Flip Focus` and bundle ID to `com.flipfocus.app`. |
| `.gitignore` | Added ignore rules for `android/key.properties`, `.jks`, and `.keystore` signing files. |
| `README.md` | Replaced short note with private beta tester README. |
| `CHANGELOG.md` | Added unreleased and planned v0.1.0 local beta sections. |
| `PRIVACY.md` | Added external beta privacy policy. |
| `LICENSE_DECISION_REQUIRED.md` | Added honest license decision note instead of inventing a license. |
| `RELEASE_CHECKLIST.md` | Added Flip Focus-specific private beta checklist. |
| `lib/l10n/app_en.arb` | Updated English beta wording for stop/save, Last 7 days, account/VIP, privacy. |
| `lib/l10n/app_ru.arb` | Updated Russian beta wording for stop/save, Last 7 days, account/VIP, privacy. |
| `lib/l10n/generated/*` | Regenerated localization output. |
| `lib/features/account/screens/account_screen.dart` | Removed clickable social login placeholder buttons; added clear account unavailable beta message. |
| `lib/features/settings/screens/privacy_policy_screen.dart` | Added privacy statements for no payments, no analytics/crash reporting, and local device APIs. |
| `lib/data/local/session_local_storage.dart` | Added defensive parsing for malformed SharedPreferences session JSON. |
| `lib/data/repositories/session_repository.dart` | Skips invalid/missing-field session entries safely. |
| `test/session_repository_test.dart` | Added corrupted storage and mixed valid/invalid session tests. |
| `test/widget_test.dart` | Added checks for updated localization, account placeholder state, and privacy text. |

## 3. Before / After

| Area | Before | After |
| ---- | ------ | ----- |
| Package ID | Android used `com.FlipFocus.Akiro`; namespace was `com.flipfocus.flip_focus`. | Android namespace/application ID are `com.flipfocus.app`. |
| Metadata | Web/macOS contained `flip_focus` and "A new Flutter project." metadata. | Web/macOS metadata says Flip Focus with local beta description. |
| README | Very brief project note. | Beta tester README with run/test/build/privacy/limitations notes. |
| CHANGELOG | Missing. | `CHANGELOG.md` exists. |
| PRIVACY.md | Missing external privacy file. | `PRIVACY.md` exists and documents local-only beta behavior. |
| License decision | No license file or decision note. | `LICENSE_DECISION_REQUIRED.md` says owner must choose before public release. |
| Account placeholders | Clickable Google/Apple/Facebook/Telegram buttons showed a future snackbar. | Provider buttons are hidden; Account screen states no account or payments in this version. |
| VIP placeholders | VIP card could feel payment-adjacent. | VIP says "coming later" and not available in beta; no payment flow exists. |
| Corrupted storage handling | Bad JSON or missing fields could crash history/statistics. | Bad entries are skipped; valid entries still load. |
| Clear wording | Button said "Clear" while saving partial sessions. | Button says "Stop and save" / "Остановить и сохранить". |
| Last 7 days wording | Stats label said "Week" while logic used rolling 7 days. | Stats label says "Last 7 days" / "Последние 7 дней". |
| In-app privacy text | Mentioned local storage and no backend, but lacked payments/analytics/device API clarity. | Mentions no account, backend, cloud sync, payments, analytics/crash reporting, and local sound/vibration/wakelock APIs. |
| Signing file protection | Signing files existed locally and were not explicitly ignored by project rules. | `.gitignore` ignores `android/key.properties`, `.jks`, and `.keystore` files; README warns never to commit them. |
| Release checklist | Missing. | `RELEASE_CHECKLIST.md` exists. |
| Tests | 12 tests passed before. | 16 tests passed, including corrupted storage and updated localization/placeholder checks. |

## 4. Command Results

| Command | Result | Notes |
| ------- | ------ | ----- |
| `flutter pub get` | Passed | Same dependency notice: 4 packages have newer versions incompatible with current constraints. |
| `flutter analyze` | Passed | `No issues found!` |
| `flutter test` | Passed | 16 tests passed. |
| `flutter build linux` | Passed | Built `build/linux/x64/release/bundle/flip_focus`. |
| `flutter build apk` | Passed | Built `build/app/outputs/flutter-apk/app-release.apk` at 51.2 MB. Warning remains for future Flutter Kotlin Gradle Plugin migration in `package_info_plus` and `wakelock_plus`. |

## 5. Remaining Blockers

### Before private beta

- Complete manual device tests for sound, vibration, keep-screen-awake, background/resume, phone layout, and desktop layout.
- Confirm local signing files are never committed or shared.
- Confirm final tester distribution channel and package signing process.

### Before public beta

- Choose project license.
- Decide whether to hide VIP entirely or keep beta-disabled copy.
- Add stronger integration/widget tests for fullscreen timer flows.
- Add storage cleanup/migration strategy if local data format evolves.

### Before public store release

- Create final public privacy policy URL.
- Finalize store metadata, screenshots, app icon/splash polish, and release notes.
- Resolve future Kotlin Gradle Plugin warning by updating affected plugins when compatible versions are available.
- Add public-ready legal/release review.
- Do not ship accounts, cloud sync, payments, subscriptions, or VIP until real implementations and policies exist.

## 6. Final Verdict

Ready for self-test: Yes.

Ready for close testers: Yes, after manual device checks are completed.

Ready for public release: No.

Top 5 next tasks:

1. Run the manual beta checklist on a real Android phone and Linux desktop.
2. Verify signing files remain private and outside version control.
3. Choose a license before any public distribution.
4. Add fullscreen timer widget/integration tests for stop-and-save and completion flows.
5. Prepare an external privacy policy URL and store metadata before any public release.
