# PlayToCode

## Restored offline Lab 1.0.16+17

The iPhone Lab starts from `lib/dev_main.dart`. It includes the developer desk, learner preview, Quests and Profile. Lab progress is temporary. No Firebase account or backend is needed.

To reproduce the standalone iPhone Lab from this snapshot, use a fresh checkout in a path without spaces. The patch below restores the offline dependencies and iOS build settings. Select your signing team for Runner in Xcode before running on a physical device.

```sh
git apply docs/offline-lab.patch
flutter pub get
flutter run --profile --dart-define=LOCAL_LAB=true -t lib/dev_main.dart
```

See [Lab controls](docs/developer-lab.md). The unpatched project also contains a separate connected app. Its default entry point opens a different interface and can replace the Lab if installed under the same bundle ID.

## Connected development environment

Flutter C++ learning app with a connected Classic Campaign and instructor-authored weekly campaigns. Firebase Authentication handles accounts; a Node.js API owns grading, learning progress, rewards and class permissions. The instructor dashboard is a separate web app.

### Run locally

Double-click **Start PlayToCode.command**, or run `./tools/start_local.sh`. Requires Flutter, Node.js 22, Java and Python where used. The launcher starts local Firebase emulators if needed, seeds local test accounts and starts the Flutter web client. It uses the installed Flutter SDK, with `FLUTTER_BIN` available to override its path. Stop an already running student preview on port 8082 before using the launcher.

- Student: http://127.0.0.1:8082
- Instructor: http://127.0.0.1:5055
- Local test emails: student@playtocode.test / instructor@playtocode.test
- Local test password: `PlayToCode2026!`

These accounts exist only in the emulators. The launcher prints the seeded lobby code. Review and publish the seeded assignment in the instructor dashboard before joining it as a learner.

## Features

- Classic campaign: 17 units, 51 lessons, 255 scaffolded interactions with explanations, introductions and hints.
- Choice, output prediction, option-based blank completion and code ordering.
- Server-owned lesson progression, resumable sessions and mistake review.
- XP, gems, achievements, daily goals, UTC streaks with a purchasable one-day freeze, avatars and themes.
- Weekly global XP leaderboard with a fresh ranking each Monday UTC.
- Instructor classes, lobby codes, private drafts, JSON import/export, level/question editing and version-aware publication.
- In Instructor Studio, select a class, create a weekly campaign, attach a text PDF, TXT or Markdown sheet, then choose **Generate questions from sheet**. Use numbered Exercise, Problem or Task headings. Review each level and any skipped items, save, then publish. Students join through Weekly using the class code.
- Conversion uses local C++ concept templates and simple code questions. Exact matches to the bundled Assignment 6 PDF use its prepared questions. Scans require OCR first. Attachments stay private to the instructor.
- Lab’s Weekly tab accepts SPARK6 for Assignment 6 or pasted instructor JSON. Switch learners to compare local results by name in memory. The connected Weekly tab uses instructor codes and ranks members by distinct levels completed in the selected published assignment version. Ties share a rank. Review lives in Profile. Use the connected app for live lobbies, saved scores and server grading. Instructor JSON includes answer keys and is for preview only.

The questions are authored/adapted for the app from introductory concepts. Exercism C++ material is pinned and attributed under MIT; see docs/content-provenance.md. Displayed code is not executed by a compiler at runtime.

## Project layout

- lib/screens/online_portal.dart — connected learner experience.
- lib/services/cloud_service.dart — authentication and API client.
- backend/src — authorization, grading and progress/reward rules.
- backend/content/classic.json — authoritative connected curriculum.
- assets/content/classic.json — bundled copy for the older local-only mode.
- instructor — separate dashboard.
- tools — curriculum and release preparation.

## Verification

Run `flutter analyze`, `flutter test` and `flutter build web --release` from this directory. From backend run `npm test`; with emulators running also run `npm run test:integration` and `npm run test:rules`. See docs/connected-implementation-status.md for actual results and unresolved release gates.

## Production

A real Firebase project has not been configured or deployed. Follow docs/firebase-setup.md. Production uses explicit client settings and emulator mode disabled. Never deploy the demo configuration or include admin credentials in either client.

The previous local-only app is preserved via `--dart-define=LOCAL_ONLY=true`.
