# Architecture

## Technology choice

Flutter/Dart matches the author's existing experience and shares app code across web and mobile. Material widgets handle platform input, navigation and accessibility. ChangeNotifier provides explicit state changes without an extra state-management framework. SharedPreferences stores one versioned JSON state snapshot; its writes are serialized so a slower earlier write cannot replace later progress. Flutter SVG renders the existing Hex artwork. Fonts are bundled, so opening a lesson does not depend on a font CDN.

## Data flow

Bundled curriculum JSON → validated typed Curriculum/Unit/Lesson/Question → screen rendering → domain grading → attempts/mistakes/completion → queued state save → reactive UI.

An answer is checked once and must be checked before proceeding. Correctness uses indexed choices or an exact ordering permutation. Lessons award 40 XP only on first completion. The app accepts mistakes as part of practice and offers a targeted review queue rather than restricting learning with hearts. Finishing all questions, not achieving a perfect score, unlocks the next lesson.

## Persistence

The save contains local name, daily question goal, completions, XP, question counts by local calendar date, first attempts, mistakes and the current session. A current session includes selected answer/order and checked state, so resuming cannot silently re-award an attempt. A session cannot be replaced until the learner discards it. A malformed session can be dropped while retaining valid completed progress. Backup imports are validated before replacing state.

This is a device-local app in the agreed milestone. Credentials, server grading, social leaderboards and cloud sync are intentionally future architecture decisions rather than fake implementations. A backend can later provide account-bound persistence and instructor campaigns through a service interface without replacing the lesson renderer.

## JSON and partner boundary

The Classic format groups units, lessons and questions. It is stricter than the older prototype. No partner agreement is implied. Agree an explicit conversion contract for weekly assignments before integrating that campaign. The partner owns academic question generation/approval; this app owns validation, interaction and progress.

## Research

Learning evidence for the thesis comes from the planned independent pre/post and delayed tests against conventional practice. Local XP and accuracy are practice-feedback metrics, not proof of learning effects.
