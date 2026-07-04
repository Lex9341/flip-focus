# Changelog

## Unreleased

- Moved onto `~/Projects/platform-server`, a shared multi-tenant backend (Node/Express/PostgreSQL/Prisma) instead of a Flip-Focus-specific server: email/password accounts, rotating refresh tokens, generic session history sync, account deletion, and Google Play Billing purchase verification. See `platform-server/README.md`. Accounts remain fully optional; the app works offline without one.
- Added real sign-in/create-account UI, session sync to the backend when signed in, and a "Delete account" flow (Account screen).
- Added a real Google Play Billing VIP purchase (`vip_lifetime`) unlocking a new "Amber Gold" theme, server-verified before any entitlement is granted.
- Updated `PRIVACY.md` and the in-app privacy policy to describe what account/sync/billing data is sent to the server, and how to delete it.
- Added a full local session History screen (Stats → View all) with delete-single and delete-all, both behind a confirmation dialog.
- Added timer/focus session recovery: an in-progress session is checkpointed locally and, after a killed/restarted app, can be resumed or discarded as a partial session on next launch.
- Added inline validation messaging for invalid custom timer minutes instead of silently ignoring bad input.
- Added 25 minutes to the quick-select timer chips so the default duration is always visible as a choice.
- Hardened local session loading so corrupted stored entries are skipped instead of crashing history/statistics.
- Cleaned beta metadata for Android, web, and macOS.
- Clarified account, VIP, payment, cloud, privacy, timer stop, and rolling week wording.
- Added beta privacy, release checklist, and license decision documentation.
- Added roadmap and backlog documentation for post-v0.1 features without enabling fake future flows.

## v0.1.0 - Planned Local Beta

- Local-first focus timer.
- Preset and custom normal timer.
- Focus/break cycle timer.
- Completed and partial local session saving.
- Local history and statistics.
- Theme and language persistence.
- English and Russian localization.
- No account, backend, cloud sync, payments, or real VIP features.
