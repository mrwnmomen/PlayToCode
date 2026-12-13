# PlayToCode Lab

Run the separate debug entry point from the project root on a development machine with Flutter configured.

```sh
flutter run --debug -t lib/dev_main.dart
```

For Chrome, add `-d chrome`. A physical iPhone requires signing and an attached Flutter debug session. A different Dart entry point alone does not create a distinct iOS app identity. Use a separate development bundle ID for side-by-side testing. The normal app starts from `lib/main.dart`, which does not import Lab. Lab refuses release builds. For a standalone personal iPhone build, use a separately signed Lab target with its own bundle ID. Run this inside that Lab target folder.

```sh
flutter run --profile --dart-define=LOCAL_LAB=true -t lib/dev_main.dart
```

The explicit profile option uses precompiled code for Home Screen launches. A debug install needs Flutter or Xcode to start it on a physical iPhone. Do not use the regular learner bundle ID for the Lab.

## What to try

- **Learner** sets up onboarding, mid-course, final lesson, graduation, mistakes and long names with large counters. Change XP, lesson unlocks, daily goal, streak or the simulated date. Open the learner preview and return with **Back to Lab**.
- **Explore** searches lessons and questions by title, ID, concept, code and option. Filter by type or mistakes. Expand a question to inspect the key, hint and explanation. Starting at a question unlocks earlier lessons and answers earlier questions in that lesson correctly. It replaces the current sandbox session.
- **Session** grades right or wrong, advances, finishes, opens the scorecard, fills the review queue or resets first attempts. Use the play button in the header to resume.
- **Tools** sets the preview width cap, text scale, accessibility flags, direction and performance overlay. Test display settings on screens that honor the corresponding Flutter flags. The width cap cannot enlarge a physical screen. Debug frame timing is for investigation only.
- **Tools → Check curriculum** checks key structure and common authoring mistakes. **Simulate full run** uses another in-memory learner to grade every question, unlock each lesson and restore progress after each lesson. Neither operation runs C++ or establishes that a human-authored answer is correct.
- **Tools → Snapshots & backups** offers three in-memory slots and one-step Undo. Slots preserve the course, simulated date offset, save, scorecard and simulated error. Copy save JSON and draft course JSON separately before restarting. Import the matching course before importing a learner save.
- **Tools → Diagnostics** provides an action log and a copyable report with course identifiers, progress and recent actions. Inspect the report before sharing. The simulated warning tests the retry UI without failing actual disk writes.

Lab never connects to the leaderboard or writes learner preferences. Changes live in memory and disappear on exit or hot restart. Draft imports are local. Copy actions write to the system clipboard only when requested.

## Verification

```sh
flutter analyze
flutter test test/dev_lab_test.dart
flutter test
```

## Daily streak feedback

The first completed lesson of the day plays the streak animation on the results screen. Practice answers still count toward the streak. Reviews and abandoned lessons leave the celebration available. Later completions play their own result sound. The device stores a separate celebration date for Lab, local play and each connected account. Lab uses its simulated date, local play uses the device calendar and connected play uses UTC. The marker survives an app restart.

Open **Tools → Sound & touch** to preview the seven cues. A preview never consumes a daily celebration. To try the full sequence again, advance the Lab clock one day and finish a lesson.

The seven cues use original synthesized sounds. Run `python3 tools/make_sounds.py` to regenerate the bundled WAVs and the preview with the Python standard library. The preview plays button pop, tap, correct, retry, streak, complete and perfect in that order. The prior Kenney pack and its CC0 notice remain in `tools/audio` for reference.
