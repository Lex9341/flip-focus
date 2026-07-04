# Flip Focus Backlog

This backlog captures future work planned after v0.1. Items are grouped by priority and dependency level.

## Next Local-First Work

- [x] Build full session history screen.
- [ ] Add session details screen.
- [x] Add delete single session.
- [x] Add delete all local sessions with confirmation.
- [ ] Add export local sessions to file.
- [ ] Add import local sessions from file.
- [x] Add tests for delete.
- [ ] Add tests for export/import.
- [ ] Update privacy docs for delete/export/import behavior.

## Statistics

- [ ] Add chart component for daily focus time.
- [ ] Add chart component for last 7 days.
- [ ] Add calendar week option or clearly keep rolling-week wording everywhere.
- [ ] Add month detail view.
- [ ] Add streak calculation.
- [ ] Add focus/timer filter.
- [ ] Add finished/partial filter.
- [ ] Add date-boundary tests.

## Timer Reliability

- [x] Persist running timer state locally.
- [x] Restore active timer after app restart if safe.
- [x] Autosave checkpoints while timer is running.
- [ ] Add lifecycle tests for background/resume behavior.
- [ ] Add manual QA cases for process death.
- [ ] Decide how to handle abandoned timers.

## UX and Accessibility

- [x] Add custom timer validation message.
- [ ] Add editable timer presets.
- [ ] Add focus plan presets.
- [ ] Improve desktop navigation.
- [ ] Add onboarding/help screens.
- [ ] Add accessibility pass for large text.
- [ ] Add contrast review for all themes.

## Local Personalization

- [ ] Add more free themes.
- [ ] Add optional custom colors.
- [ ] Add sound selection if platform APIs allow.
- [ ] Add local goals.
- [ ] Research local reminders and notification permissions.

## Documentation and Release

- [ ] Choose license.
- [ ] Add final `LICENSE`.
- [ ] Prepare public privacy policy URL.
- [ ] Prepare store metadata.
- [ ] Prepare screenshots.
- [ ] Complete Android manual QA.
- [ ] Complete Linux manual QA.
- [ ] Verify signing key process without committing secrets.
- [ ] Resolve or document Kotlin Gradle Plugin warning before public release.

## Account, Sync, and Billing (v0.6.0 - Implemented)

- [x] Decide whether accounts are needed (yes, optional).
- [x] Design and build backend architecture: moved onto the shared, multi-tenant `~/Projects/platform-server` (Node/Express/PostgreSQL/Prisma) instead of a bespoke per-app backend.
- [x] Design sync approach (append-only local-first, best-effort mirror, merge on sign-in - no update-conflict resolution needed since sessions are immutable once saved).
- [x] Design and build account deletion flow (password re-entry, server-side cascade).
- [x] Update privacy/legal docs before implementation (`PRIVACY.md`, in-app privacy screen).
- [x] Choose purchase model: single non-consumable `vip_lifetime` product.
- [x] Choose billing provider: Google Play Billing.
- [x] Design and build entitlement storage and server-side verification (never trusts the client).
- [ ] Add security review before any public/production release.
- [ ] Design user data export flow (still open; separate from the sync upload path).
- [ ] Add security review specifically of the token rotation/reuse-detection design.

## Not Yet Implemented

- [ ] Social login (Google/Apple/etc. sign-in) - only email/password exists today.
- [ ] Apple In-App Purchase / Stripe - only Google Play Billing exists today.
- [ ] Real subscriptions (only a one-time non-consumable purchase exists today).
- [ ] Analytics.
- [ ] Crash reporting.
- [ ] Multi-device conflict handling beyond last-write-wins-by-immutability (fine today since sessions can't be edited, would need revisiting if that ever changes).
