# Verification for v1.0.10+11

- All 59 Flutter tests passed. Analysis of the app and changed widget tests reported no issues. The map tests cover upper and lower menu overlap, iPhone safe insets, last-lesson visibility and dot clearance for one through six islands.
- Flutter renders at 320, 393 and 430 logical pixels passed. Inspect the [scrolling map](checks/v1.0.10/ui11-393-mid.png), [final section](checks/v1.0.10/ui11-393-end.png), [question](checks/v1.0.10/ui11-393-blank.png) and [walkthrough](checks/v1.0.10/ui11-393-walk.png).
- All 51 Classic examples matched the expected results in a local C++17 harness. It provided the headers, entry points and sample input required for the snippets. The 208 walkthrough steps use authored explanations and line references.
- Eleven backend tests passed. The Firebase emulator integration checked draft selection and ordering, ownership, stale submissions and clearing drafts after grading. The connected changes have not been deployed.
- Xcode built the iOS Lab profile and the code signature passed verification. Physical-device testing is pending for this version.

# Verification for v1.0.9+10

- All 50 Flutter tests passed in the isolated project copy. They cover the full Classic campaign, review dates and backup migration, wrong-answer feedback, retry without extra XP, streak reset, narrow-screen search, Lab and connected screens.
- Flutter analysis of the app and changed tests reported no issues. The widget rendering harness completed at 320, 390 and 768 logical pixels.
- Ten backend tests and six authoring and release checks passed. The Firebase emulator integration covered scheduled visibility, owner-only reporting, answer privacy, opt-in rankings and practice after correcting mistakes.
- The first local source assignment converted into 11 editable lessons. These generated questions still need a teacher’s review before publication.
- The signed iOS profile build used the Lab entry point. Its bundled Classic content matched the project and backend copy byte for byte. The connected backend was not deployed.

## Earlier verification records

# Verification — 14 October 2026

Targets verified: native iPhone 18 Pro simulator (iOS 27, Xcode 27) and Flutter release web app at http://localhost:8082. SDK: official Flutter 3.47.7 / Dart 3.13.5; downloaded archive SHA-256 matched the official release manifest.

## Acceptance evidence

| Requirement | Evidence |
|---|---|
| Flutter implementation | Flutter platform runners in web/, android/, ios/; Dart source in lib/; successful release web build. |
| Onboarding/profile | Widget tests save and restore name/daily goal; browser onboarding completed. |
| Complete Classic content | campaign_test.dart validates 6 units, 18 lessons, 90 unique questions, each answer key and ordering permutations. |
| Curriculum progression | Automated run completes every lesson, restores between units, unlocks all18 and awards exactly720 XP. |
| Exercise interactions | Browser completed choice, blank, output and a five-line ordering task; widget tests also exercise ordering and disabled answer controls. |
| Feedback | Deliberate wrong browser answer showed explanation; subsequent correct responses yielded4/5 and80%. |
| Resume | Browser saved selected answer on question2, reloaded, resumed with the selection intact; session restore/guard tests pass. |
| Rewards | Browser completion awarded40XP and unlocked lesson2. Tests verify replay cannot award another completion reward. |
| Review | Browser review showed the one missed question, correct answer cleared it to0, review earned0XP. Tests cover mixed review eligibility and persistence. |
| Goals/streak/quests | Browser showed5/5 daily questions and1-day streak. Tests cover local date streaks and achievement widgets. |
| Backups/reset | Widget tests reject malformed backup then restore valid completed progress; cancel/confirm reset tests pass; domain imports are atomic. |
| Storage failures | Domain tests cover damaged session recovery and retry-save behavior. |
| Responsive/accessibility | Lesson widget tested at320×640 with1.8× text scale. Browser inspected in narrow viewport. Code panel has an explicit semantics label. |
| Tooling |24 tests pass; flutter analyze reports no issues; Flutter release web compilation succeeds. |

Logs: checks/tests.txt and checks/build.txt. The browser test used a local Coder profile; one completed lesson remains as verification state. Use You → Reset learning progress for a fresh campaign.

## Native iOS and Figma update

- Xcode simulator build succeeded with saved project settings (no command-line BUILD_DIR or signing override); installed and launched `com.example.playtocode` on iPhone 18 Pro.
- Visually inspected the final island map, stats icons and native glass navigation. Native tab switching works.
- Opened the fullscreen lesson introduction, started lesson 1, selected and checked an answer, verified correct feedback, advanced and saved the session. The map exposes Resume afterward.
- Native navigation uses UIKit UIGlassEffect on iOS 26+ and SF Symbols. The simulator screenshot is `ios-map.png`.
- Figma assets, fonts and geometry were applied to welcome, map, lesson introduction, questions, feedback and results. Real content, accessibility scaling, native safe areas and requested glass navigation are intentional adaptations.
- Latest analyzer is clean; all 24 tests pass; release web build succeeds. Logs are in `checks/`.

## Remaining scope limits

Physical devices, Android builds and app-store distribution were not tested. Online accounts, cloud sync, live leagues and University Campaign import remain deferred by the user's milestone choice. Arbitrary C++ execution is not part of these pre-authored exercises.

The working SDK is installed at `/Users/marwan/Developer/playtocode-flutter`; PATH and the original Desktop SDK were not replaced. Use `Open in Xcode.command` for configuration and launch instructions in `ios-presentation.md`. Simulator build products and Flutter build cache use local temporary storage to avoid iCloud file metadata and timeout problems.
