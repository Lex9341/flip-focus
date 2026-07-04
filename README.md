# Flip Focus

Flip Focus is a local-first Flutter focus timer for private beta testing. It helps testers run simple timers, use focus/break cycles, save completed or partial sessions, and review local statistics without an account or backend.

## Current Status

Flip Focus is being prepared as a v0.1 local beta build. It is not a public store release yet.

## What Works Now

- Normal timer with preset durations.
- Custom timer from 1 to 1440 minutes.
- Start, pause, resume, and stop-and-save behavior.
- Partial session saving when a timer is stopped early.
- Focus/break cycles with useful focus time separated from break time.
- Local session history.
- Statistics for today, last 7 days, month, all time, best day, average active day, session count, and partial sessions.
- Theme persistence.
- Language persistence for English, Russian, and system default.
- Sound, vibration, and keep-screen-awake preferences using local device APIs where supported.
- In-app privacy page.

## What Does Not Work Yet

- No account system.
- No Google, Apple, Facebook, or Telegram sign-in.
- No backend.
- No cloud sync.
- No payments.
- No subscriptions.
- No real VIP features.
- No public store-ready legal/release package yet.

## Run

```sh
flutter pub get
flutter run
```

## Test

```sh
flutter analyze
flutter test
```

Manual testing should also cover:

- Phone-sized layout.
- Tablet/desktop layout.
- Timer background and resume behavior.
- Sound, vibration, and keep-screen-awake on real devices.
- English and Russian language switching.
- Partial session saving after stopping a timer early.

## Build

Linux:

```sh
flutter build linux
```

Linux sound playback uses GStreamer through `audioplayers`. On Arch Linux,
install the common plugin packages before testing sounds:

```sh
sudo pacman -S --needed gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly gst-libav
```

Android APK:

```sh
flutter build apk
```

Never commit signing keys or `key.properties`. Local signing files such as `android/key.properties`, `*.jks`, and `*.keystore` must stay private.

## Local Data

Flip Focus stores data locally with `SharedPreferences`.

Stored data includes:

- Timer session history.
- Focus session history.
- Theme choice.
- Language choice.
- Sound preference.
- Vibration preference.
- Keep-screen-awake preference.

The app does not send this data to a server in the current beta.

## Privacy Summary

Flip Focus is local-only in the current version. There is no account, backend, cloud sync, payment flow, analytics, or crash reporting currently implemented. Sound, vibration, and wakelock use local device APIs. See [PRIVACY.md](PRIVACY.md) for the beta privacy policy.

## Known Limitations

- In-progress timers are not restored after process death.
- Stats use a rolling "Last 7 days" value, not a calendar week.
- Full session history management, delete/export, charts, categories, and streaks are not implemented.
- Platform support for sound, vibration, and wakelock can vary.
- Linux sound requires GStreamer plugins to be installed by the user.
- This project directory may contain local signing files on a developer machine; they must not be shared or committed.

## Roadmap

Future work is documented in [ROADMAP.md](ROADMAP.md) and [BACKLOG.md](BACKLOG.md). Planned work includes local history management, export/import, better statistics, timer recovery, accessibility improvements, optional local personalization, and later research for accounts, cloud sync, payments, VIP, analytics, and crash reporting.

Account, cloud, payment, VIP, analytics, and crash reporting work must remain unavailable until real implementations, privacy/legal updates, and tests exist.

## Tester Notes

Use [MANUAL_QA.md](MANUAL_QA.md) and [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) before sharing a private build.

## How To Report Bugs

Report bugs with the platform, device model, app version, selected language, theme, exact timer/focus settings, steps to reproduce, expected result, actual result, and whether sound, vibration, or keep-screen-awake were enabled. Never attach signing files, `android/key.properties`, `.jks`, or `.keystore` files to bug reports.
