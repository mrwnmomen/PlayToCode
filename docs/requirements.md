# Classic Campaign acceptance criteria

The local campaign includes a saved profile, progress, review, XP, streaks and achievements. The separate connected app supports accounts, opt-in global standings and weekly assignments. Lab uses temporary practice data.

1. Flutter/Dart app, independent of the earlier Expo implementation; web runs without Xcode, platform projects support later Android/iOS builds.
2. Figma-derived Spark Foundry palette, bundled Hex artwork, local fonts and responsive navigation.
3. Onboarding captures name and daily question goal. Profile edits persist.
4. 17 curricular units, 51 lessons and 255 assessed interactions. Each lesson teaches concepts before assessment; questions have hints and explanations.
5. Multiple choice, output prediction, blank-token selection and code ordering all work with correct/incorrect feedback.
6. Check is gated, cannot grade twice, and next cannot skip unchecked questions. Completion unlocks subsequent lessons. Finished lessons remain available for replay.
7. Lesson state survives exit/reload. Starting another practice cannot silently overwrite it. User can discard deliberately.
8. One-time lesson XP, real daily-question count, practice-day streak and achievement conditions. No simulated social data.
9. Incorrect questions enter review; correct practice clears them. Review prioritizes mistakes, then scheduled practice, then a mixed round. Learners can choose a unit locally.
10. Local state is versioned and validated. Storage errors are visible. Backup export/import and confirmed progress reset work.
11. Automated domain, widget and complete-curriculum checks plus runtime browser inspection. Build/analyzer output and limitations recorded.

Completion evidence must be recorded in verification.md after checks run; this checklist alone does not prove completion.
