# Release progress — 9 December 2026

## Newly verified

- iOS simulator compilation succeeded: `/private/tmp/playtocode-ios/build/ios/iphonesimulator/Runner.app`.
- All 30 Flutter tests pass after the latest changes. Durable output is in `.local/verification/flutter-tests.log`, with exit code 0 in `flutter-tests.exit`.
- Through the real instructor web UI: signed in, opened a class, imported the prepared assignment JSON, edited a hint, checked incorrect-option feedback, saved and published the weekly campaign.
- Through the real learner web UI at a 390 × 844 viewport: signed in, joined class code `5DC025AF92`, opened the published eight-level campaign, completed four questions, received specific incorrect-answer feedback and a result of 3/4, +40 XP and +10 gems. Returning showed a one-day streak, one completed level and the next unlocked level. Refreshing the league showed Learner with 40 XP.
- Fixed dashboard controls incorrectly visible despite their hidden attributes. Verified the corrected visibility in the browser.
- Production bundle preparation test passes after adding asset revalidation headers.

## Corrections implemented after visual QA

- Refresh league/course data after lessons and refresh rankings when opening League.
- Update the current weekly league display name when a profile name changes.
- Derive bay unit labels from actual unit membership rather than assuming three lessons per unit.
- Expose C++ snippets to screen readers while keeping selectable code visually intact.
- Reserve space for the Firebase web-emulator warning so it does not cover navigation labels.
- Use FlutterFire's native demo-project initialization for platform-correct local Firebase options.

The client changes are covered by the 30 passing tests. The latest web release still needs rebuilding and visual verification; the profile-name backend change needs its updated integration check.

## Native launch remains in progress

The first iPhone 18 Pro simulator remained on the Apple boot screen for over 40 minutes. Xcode reported Mach error -308 (server died). It was shut down without resetting its data. A separate iPhone 17e simulator was selected through Xcode Product → Destination and launched. Its normal first-boot progress bar appeared. No successful native account/lesson interaction has yet been observed.

## Production is still unconfigured

The project still uses `demo-playtocode` and local emulators. A real Firebase project, registered client settings, Hosting sites, Storage bucket, production environment settings and native signing configuration remain required. No paid resources or production deployment have been activated. Do not treat a successful simulator build as proof of a completed production release.

## Follow-up verification

- Latest Flutter analyzer: no issues found.
- Updated backend integration passed, including profile-name propagation to weekly league entries.
- The Xcode launcher now prepares and opens the native workspace outside the iCloud folder and paths containing spaces.
- Native inspection exposed an actual startup failure: Firebase Installations rejected the empty API key supplied by FlutterFire’s demo initializer. Replaced it with explicit platform-specific emulator options and a non-secret format-valid placeholder. Native relaunch remains required to verify this correction.
- Latest web rebuild is in progress from the native snapshot, now including web assets.

- Updated web release compiled successfully and was copied to the served web folder. Xcode was instructed to stop the crashed instance and run the corrected app; successful native interaction is still pending.

## Native interaction findings

The corrected Firebase options now launch successfully to the real native sign-in screen. Entering the local learner credentials reached Firebase Auth, which reported keychain error -34018 (required entitlement absent). The existing simulator configuration disabled signing. Changed simulator signing to ad-hoc and added the app’s keychain access group for all Runner configurations. Rebuild and successful sign-in verification remain pending. The production signing identity is unaffected by the simulator-specific override.

- iOS simulator rebuild with ad-hoc signing and keychain entitlement succeeded (56.3 seconds). Xcode relaunch requested; sign-in success has not yet been observed.

## Native end-to-end verification completed

On iPhone 17e / iOS 27.0, the ad-hoc-signed Xcode build successfully authenticated the local learner account. Completed all five questions of Meet a C++ Program, including reordering a complete C++ program with the native up/down controls. Server feedback returned 5/5, +50 XP and +15 gems. Returning to Classic displayed 1/33 completed, next lesson unlocked, and account totals of 90 XP / 25 gems / one-day streak. Opening League automatically showed Learner with 90 XP. Weekly loaded the existing Introduction to C++ class and published Assignment 6 with 1/8 levels complete and the next level available. The native weekly layout was visually inspected and its navigation labels remained visible.

The rebuilt web client was also signed into successfully. Its Classic map shows the current 33-level curriculum, and the published weekly map displays the saved 1/8 progress and corrected single-unit bay labels. These observations supersede the earlier pending native-sign-in notes above. Production cloud provisioning and distribution signing remain incomplete.

## Production build guard

Added a production build command that passes the prepared Firebase definitions to Flutter and records hashes of the student build, instructor files and deployment settings only after a successful build. Both generated Hosting targets run a predeploy verifier. Tests pass for missing build records, changed/added assets, emulator mode rejection and an intact production artifact set. These are packaging tests, not evidence of a real production deployment. Firebase project sign-in is still pending.
