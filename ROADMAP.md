# Flip Focus Roadmap

This roadmap documents planned work after the v0.1 private beta. It is not a promise that every feature is implemented today.

## Product Principles

- Keep the app useful without an account.
- Keep timer, focus, stats, settings, language, theme, and local storage stable.
- Do not add fake account, payment, cloud, or VIP flows.
- Prefer local-first features before backend features.
- Add privacy/legal updates before collecting or sending any new data.
- Add tests with each meaningful behavior change.

As of v0.6.0, real (not fake) optional accounts, backend sync, account deletion, and Google Play Billing VIP purchases are implemented - see "v0.6.0 - Accounts, Sync, and VIP" below. The app still works fully offline without ever creating an account.

## v0.1 - Private Local Beta

Goal: make Flip Focus safe and honest for close testers.

- Local normal timer.
- Local focus/break cycles.
- Completed and partial session saving.
- Local stats for today, last 7 days, month, all time, best day, active-day average, session count, and partial sessions.
- English and Russian localization.
- Theme, language, sound, vibration, and keep-screen-awake settings.
- Defensive loading for corrupted local session storage.
- In-app and repository privacy documentation.
- Clear account, VIP, payment, backend, and cloud sync unavailability.

## v0.2 - Local History and Data Control

Goal: make local data more useful and controllable without adding accounts or cloud.

- Full session history screen.
- Session details view.
- Delete individual sessions.
- Delete all local sessions.
- Export local session data to a file.
- Import local session data from a file.
- Manual backup and restore docs.
- Data retention explanation in privacy docs.
- More storage edge-case tests.

## v0.3 - Better Statistics

Goal: help users understand focus patterns while staying local-first.

- Charts for daily and weekly focus time.
- Calendar-week and rolling-week labels or toggle.
- Month detail view.
- Streaks.
- Best focus day and best focus week.
- Focus/timer filters.
- Finished vs partial filters.
- Category or tag breakdown if categories are added.
- Stats tests around date boundaries and time zones.

## v0.4 - Timer Recovery and Ergonomics

Goal: improve reliability and daily use.

- Restore in-progress timer after app restart where technically reasonable.
- Autosave running timer checkpoints.
- Better background/resume handling tests.
- Custom timer validation messages.
- Optional presets editing.
- Optional focus plan presets.
- Better desktop layout/navigation.
- Accessibility pass for font scaling and contrast.

## v0.5 - Local Personalization

Goal: add polish without subscriptions or payments.

- More free themes.
- Optional custom theme colors.
- Notification/sound choices where platform support allows.
- Onboarding/help screens.
- Better empty states.
- Optional local goals.
- Optional local reminders, if platform permissions and privacy copy are updated.

## v0.6.0 - Accounts, Sync, and VIP

Goal: real, optional account system with sync and a real VIP purchase, without making accounts required.

Implemented:

- Email/password account system, with JWT access tokens and rotating, reuse-detected refresh tokens.
- Backend API: shared, multi-tenant `~/Projects/platform-server` (Node/Express/PostgreSQL/Prisma) - Flip Focus is one project/tenant on it, not a bespoke per-app backend. See `platform-server/README.md`.
- Session history sync: local save/delete is always the source of truth; signed-in devices mirror to the server best-effort and merge on sign-in.
- Account deletion flow: `DELETE /v1/account` (password re-entry required) cascades to all of that account's server-side data.
- Google Play Billing VIP purchase (`vip_lifetime`), server-verified against Google's Android Publisher API before any entitlement is granted - never trusted from the client alone.
- Privacy policy (`PRIVACY.md`, in-app privacy screen) updated before any of the above shipped.

Still open (needs the product owner's own external accounts, not just code):

- Creating the `vip_lifetime` product in Google Play Console.
- A Google Cloud service account with the Android Publisher API enabled for purchase verification.
- Choosing and paying for production hosting for the backend + database.
- Security review of the auth/billing implementation before a public release.
- Apple In-App Purchase / Stripe if payment methods beyond Google Play are ever needed.

Not allowed (unchanged):

- Fake VIP unlocks or fake purchase buttons.
- Subscription copy without an implemented subscription system.
- Payment-looking UI that only shows a placeholder.
- Making an account required to use the app.

## Future Observability Research

Analytics and crash reporting are not implemented in v0.1. If added later:

- Update privacy text first.
- Choose minimal event collection.
- Avoid storing private session details unless necessary.
- Add opt-out controls if appropriate.
- Document crash reporting provider and collected data.

## Public Release Requirements

- License decision completed.
- Store-ready privacy policy URL.
- Final app icon and screenshots.
- Manual phone and desktop QA completed.
- Signing keys kept private.
- Kotlin Gradle Plugin warning resolved or accepted with a documented upgrade plan.
- No fake login, payment, sync, analytics, or VIP flow.
