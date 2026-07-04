# Flip Focus Privacy Policy

## Overview

Flip Focus is local-first. It works fully offline without an account. Creating an account is optional and only adds cross-device sync of your session history.

## What Data Is Stored Locally

Flip Focus always stores data on the user's device first, using local app storage, whether or not an account exists. Stored data may include:

- Timer sessions.
- Focus sessions.
- Settings.
- Language choice.
- Theme choice.
- Sound preference.
- Vibration preference.
- Keep-screen-awake preference.

Flip Focus stores this data conceptually in the app's local device storage through Flutter's `SharedPreferences` APIs.

## What Data Is Stored on the Server (Only If You Create an Account)

If, and only if, a user chooses to create an account, the backend server stores:

- Email address.
- A hashed password (bcrypt). The plain-text password is never stored.
- Timer and focus session history, so it can sync across devices signed into the same account.

No data is sent to the server unless the user explicitly registers or signs in.

## Account, Sync, and Deletion

Accounts are optional. Signing in enables session history sync across devices; it does not change how the app behaves otherwise.

Users can permanently delete their account and all associated server-side data at any time from Account -> Delete account. This requires re-entering the account password and cannot be undone.

Deleting an account does not delete local session history stored on the device; that remains a separate, explicit action (clearing history locally, clearing app data, or uninstalling the app).

## Payments and VIP Status

The current beta does not include payments, subscriptions, billing, or real VIP entitlement features.

## Analytics and Crash Reporting Status

No analytics or crash reporting is currently implemented in the app.

## Local Device APIs

Sound, vibration, and keep-screen-awake behavior use local device APIs where supported by the platform. These settings do not require an account or server.

## Data Deletion

Users can delete local Flip Focus data by clearing the app data through the operating system or uninstalling the app. Platform backups may behave differently depending on device settings. This is separate from deleting an account on the server (see above).

## Future Changes

If future versions add payments, analytics, or crash reporting, this privacy policy must be updated before those features are released.
