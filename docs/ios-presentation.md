# Present PlayToCode as a mobile app

PlayToCode runs as a native Flutter iOS app. The connected build has been exercised on iPhone 17e / iOS 27.0.

## Start the services

Start the local Firebase services using `Start PlayToCode.command`. The same accounts and server-owned progress are shared by the browser and native app. Keep the services running while presenting.

## Open the iPhone app

Double-click `Open in Xcode.command`. It prepares a native build snapshot at `/private/tmp/playtocode-ios`, resolves packages and opens that snapshot’s Runner workspace. This avoids iCloud read timeouts and Firebase Swift-package problems with spaces in the original project path. Source remains in this project; rebuilding refreshes the snapshot. Do not make permanent source edits inside the snapshot.

In Xcode choose Runner → iPhone 17e, then Run (Command+R). Xcode 27 displays the simulated phone in Device Hub. Simulator presentation uses ad-hoc signing and does not require a distribution certificate. Leave simulator signing enabled: Firebase Auth needs the app’s keychain entitlement to save its session.

Sign in using the local test account shown in `firebase-setup.md` / `connected-implementation-status.md`. These emulator accounts are separate from production accounts. The native app defaults to local services at 127.0.0.1; physical phones require explicit local-network configuration.

## Verified presentation flow

Sign in → Classic → Meet a C++ Program → answer four questions and order the final program → finish → observe XP/gems and the next unlocked lesson → League → Weekly → Introduction to C++ → published Assignment 6.

Classic contains 11 units, 33 levels and 165 questions. Campaign map bays adapt to actual curriculum membership. The connected client uses Flutter navigation with native safe-area spacing. The earlier local-only client and its native glass-navigation implementation remain available separately with `LOCAL_ONLY=true`.

## Production distinction

The simulator currently uses Firebase emulators. Public deployment requires a real Firebase project and platform registration. App Store distribution additionally requires the user’s Apple signing setup. See `firebase-setup.md` and the latest release-progress document for the remaining gates.
