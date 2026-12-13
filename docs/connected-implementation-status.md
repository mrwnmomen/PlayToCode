# Connected app status — 13 December 2026

## Studio and review changes in v1.0.9+10

Attach a source JSON assignment using the original assignment picker. Schema version 1 accepts up to 30 exercises with string fields `id`, `exercise_label` and `source_text`. Use the prepared campaign picker for complete units, lessons and questions. Source conversion uses C++ rules. Inspect the proposed questions for relevance and check the reported omissions before publishing.

Week numbers are optional. The instructor enters a local release time, which the server stores as an absolute timestamp. A blank date releases a published campaign immediately. Students can refresh Weekly to load new releases. Reports cover the selected version and current class roster. First-attempt counts come from retained lesson sessions and exclude review. Deleting an unfinished session can remove its answers from these counts.

Connected practice uses UTC dates. New answers populate the schedule. Learners can keep their global weekly XP private or share a display name and points by opting in. Class standings are separate.

These changes were checked in local emulators. The signed Lab app runs offline and does not connect to the studio.

## Implemented
- Firebase email/password accounts, reset/verification UI and account deletion.
- Server-owned grading, ordered progression, XP, gems and opt-in weekly global leaderboard.
- Classic campaign: 17 units, 51 lessons and 255 questions with introductions, hints and explanations. Source attribution is in content-provenance.md.
- Weekly class enrollment through instructor lobby codes and published campaigns.
- Instructor dashboard: classes, original PDF/text attachments, prepared JSON import/export, level/question/option/answer/feedback editing, version checks and publication.
- Lesson resume/discard, mistake review, daily goals, achievements, one-day streak freezes, reward shop, avatars and themes.
- Answer keys excluded from student campaigns and active questions.
- Local runtime preparation outside iCloud, with intact cached-snapshot verification and an explicit warning if unavailable sources prevent syncing new edits.
- Persistent local emulator export/import on graceful shutdown/startup.
- Production bundle preparation for separate student/instructor Hosting sites. Nothing has been deployed.

## Verified
- 30 Flutter tests passed, including mobile class enrollment, published campaign loading and connected profile customization. Latest Dart analysis reported no issues.
- 7 backend domain tests passed. Emulator integration passed authorization, private drafts, enrollment, publication, grading, reward idempotency, leaderboard, protected profile fields, conflicts, source attachment permissions/cleanup, resume, review, purchases and deletion.
- Backend integration passed again after restoring the local runtime outside iCloud.
- Security rules denied direct client writes to protected profiles and reads of answer keys/private source files.
- Release web build rebuilt successfully in build/web after temporary files were cleared.
- Production bundle preparation check passed. No actual cloud project was used.
- 14 selected C++17 tracing/input questions compiled and matched their keys; see cpp-checks.json. This is not a complete educational review.
- Runtime snapshot test passed initial preparation, coherent fallback without partial updates and rejection of damaged cached files.
- Emulator export succeeded, including Authentication, Firestore and Storage metadata.
- Android XML inspected: release Internet permission present; debug local HTTP exception limited to localhost, 127.0.0.1 and 10.0.2.2. Release signing no longer falls back to a debug key. Native compilation is unverified.

## Local preview and restart
- Student: http://127.0.0.1:8082
- Instructor: http://127.0.0.1:5055
- Emulator console: http://127.0.0.1:4000
- Test accounts: student@playtocode.test and instructor@playtocode.test
- Emulator-only password: PlayToCode2026!
- Restored lobby code: 5DC025AF92. The sample Assignment 6 is published (version 2).
- Services run from /Users/marwan/Developer/PlayToCodeLocalRuntime. The launcher's preparation helper syncs service source files there; dependencies are pinned by the project lockfile.
- Local state is saved under .local/emulator-state, ignored by Git. Use Control+C and allow the export to finish. This data is separate from production accounts.
- Start PlayToCode.command starts local services and the Flutter web client. Stop an existing preview on port 8082 before starting another.

## Remaining release gates
- iOS distribution: real bundle ID, registered Firebase iOS configuration and distribution signing remain required. Simulator compilation, sign-in, a complete five-question Classic lesson, rewards/progression, automatic league refresh and weekly campaign loading are verified on iPhone 17e / iOS 27.0. See release-progress-2026-12-09.md.
- Android: application ID, real Firebase settings, signing key and SDK setup still need completion; no signed native build has been verified.
- Real Firebase project, Storage bucket, platform app registrations, authorized domains/emails, exact production origins and Hosting sites are not configured. No production deployment or URL verification has occurred.
- Instructor and student browser workflows were exercised: import/edit/preview/publish, join class, complete weekly lesson and view saved progress. Latest web rebuild was checked for corrected unit labels. Native question code is exposed through accessibility labels.
- Review educational correctness across the full curriculum before a student study.
- Configure project-specific privacy/support information and operational backups. Production load testing remains pending; the request limiter is per instance.
- League is a weekly global ranking; divisions/promotion are not implemented.
- Original sheets are reference attachments. Playable levels use prepared JSON or manual authoring; no automatic PDF-to-level LLM service is connected.

LOCAL_ONLY=true preserves the earlier local-only client. The default client is connected. This is not yet certified production-ready.
