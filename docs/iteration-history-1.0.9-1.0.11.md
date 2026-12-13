# PlayToCode · Continuous improvement history

**12–13 December 2026 · From v1.0.8+9 to v1.0.11+12**

The continuous-improvement request came after the v1.0.8+9 build. The first action was to install that build. Development covered v1.0.9 and v1.0.10. After the open-ended work was paused, the requested map follow-up became v1.0.11. Development remains paused.

| Version | What changed | iPhone 16 Pro |
|---|---|---|
| 1.0.8+9 | Starting point | Installed and launched at the start |
| 1.0.9+10 | Feedback, review, progress, instructor tools | Installed and launched |
| 1.0.10+11 | Code walkthroughs, question hierarchy, scrolling, session drafts | Signed and verified. Its changes shipped with the next build |
| 1.0.11+12 | Curved paths, clearance, bay spacing | Installed, launched, version and running process confirmed |

The phone runs **PlayToCode Lab**, an offline preview with temporary session data. The connected app, Instructor Studio and Firebase changes are in the project and were checked locally. They have not been deployed. Installing Lab does not connect the phone to live instructor assignments.

## What was already there

The 17-unit course, 51 lessons, 255 exercises, Classic, Weekly, Quests and Profile navigation, class codes, teal Weekly map, assignment standings, Profile review entry, break menu, streak animation and quieter system audio predate this request. The earlier instructor generator already handled PDF, text and Markdown. The changes below build on those features.

## v1.0.9+10 · Feedback and practice

### Classic questions

- Updated the 230 selection exercises across 98 concept questions, 96 output predictions and 36 blanks. Each now has four different options and four corresponding explanations, for 920 option-level feedback entries. Added a fourth choice where there were only three.
- Changed feedback so the learner sees why their chosen answer works or fails. In the printing exercise, the feedback distinguishes missing whitespace from missing quotation marks and arithmetic typed inside a string.
- Added local feedback that finds the first incorrect line across 25 ordering tasks, identifies the expected line and gives the explanation. Connected grading returns the correct order and general explanation.
- Revised ambiguous prompts, mismatched explanations, generic hints and unclear lesson goals. Some ordering prompts now explicitly specify the sequence needed for a unique answer.
- Kept question IDs stable for saved progress. Validated feedback length against the option count, retained a general explanation fallback and synchronized the Flutter and backend course copies.
- Kept solutions, explanations and per-option feedback out of ungraded student responses. The server sends the selected explanation after grading.

[Instructor appendix with all 255 exercises and 208 walkthrough steps](classic-question-register-1.0.11.md) · [Course data](../assets/content/classic.json)

### Review and lesson results

- Replaced the single review approach with three priorities. A round draws from mistakes first, then questions due for recall, then mixed practice when nothing is due. A round contains up to ten questions.
- Scheduled successful recalls at intervals of 1, 3, 7, 14 and 30 days. A miss clears that question’s interval and puts it back in the mistake queue. Correcting it starts the schedule again. Early successful practice leaves the next due date intact.
- Added local practice by unit, outstanding mistake counts, due counts, mixed-practice guidance and a short explanation of the schedule. Practice is restricted to eligible questions. The local app uses calendar days on the device. Connected review uses UTC.
- Made the local scorecard offer a direct retry when mistakes remain, an alternative to continue to the next lesson, a next-lesson shortcut when clear and mixed practice at the end of the course.
- Kept first-attempt results and one-time lesson XP separate from practice. A review round cannot overwrite an unfinished session.
- Stored due dates and review stages in local saves and backups. Added compatibility for older saves, removed unknown question IDs during restore, validated review stages and cleared scheduling data on reset.
- Added connected review scheduling and availability counts. Filtered out unavailable class content, unpublished releases and older assignment versions. Kept the source assignment associated with each reviewed question.

### Syllabus, Quests and Profile

- Added case-insensitive search across unit titles, lesson titles, lesson descriptions and concepts. Added clear-search and empty-result states, with matches grouped by unit.
- Added expandable unit summaries, completed lesson counts, unit descriptions and a direct Continue action for the next lesson. Rows distinguish replayable, ready and locked lessons, with question counts or unlock instructions.
- Added a seven-day activity display to Quests. Each day shows progress toward the daily goal, a check when reached and a screen-reader label containing the date and question count. Today is highlighted. First-try accuracy appears below the week.
- Added Profile help for resuming, streaks, topic practice, reduced motion and sound. Clarified the difference between temporary Lab data and saved local progress.
- Fixed a Profile crash by giving expandable help sections their own saved state separate from the page’s scroll position.

### Connected app and Instructor Studio

- Added optional week numbers and scheduled release times. The editor previews immediate or scheduled publication, labels drafts and scheduled campaigns, and converts the instructor's local date and time to an absolute timestamp.
- Applied release checks to student campaign lists, direct access, lesson starts and review eligibility. Learners can refresh Weekly for new releases. An instructor can still inspect their draft.
- Added an instructor-only report for the selected class and assignment version. It shows enrollment, full completion, per-level progress bars and questions most often missed on the first attempt, including prompts and missed/attempted counts.
- Excluded review attempts and former classmates from the report. First attempts are reconstructed from retained lesson sessions. Deleting an unfinished session can remove its answers from the report.
- Added source-assignment JSON import alongside prepared campaign JSON. Source schema version 1 accepts up to 30 exercises with an ID, label and source text. The converter keeps source identifiers, produces editable four-choice questions with explanations and reports skipped exercises. One source file produced 11 editable lessons. Instructor review remains necessary.
- Updated the weekly global league controls so learners can opt in or out of display-name and XP sharing without losing their XP. Classroom standings remain separate.

**Checks** — 50 Flutter tests, 10 backend tests and six authoring and release checks passed. Local Firebase checks covered scheduling, report permissions, answer privacy, league visibility and practice. Render checks covered widths of 320, 390 and 768 logical pixels.

## v1.0.10+11 · Teaching and layout

### Worked examples and interactive walkthroughs

- Added 208 authored steps across all 51 Classic lessons. Each step points to a source line and includes an explanation plus visible state such as variable values or output. Expanded examples that assumed missing setup.
- Added a worked-example viewer with line numbers, syntax highlighting, a copy action on lesson examples, an active-line highlight, automatic scrolling to that line, progress, previous, next, restart and exit controls.
- Shared the viewer across local and connected lesson introductions. Added validation for invalid line references, absent state or explanation, and malformed step lists. The backend preserves valid walkthroughs in student lesson data.
- Used a local C++17 harness to supply needed headers, entry points and sample inputs. All 51 examples compiled and matched their expected results. The app displays authored steps. It does not execute arbitrary student programs.

### Question screen and session recovery

- Removed the motivational box from the question flow and made the prompt the primary heading in local and connected lessons. Standard prompts use 30–34 logical pixels. Long prompts use 26–29. The question is exposed as an accessibility heading.
- Added a smaller purple icon and format label for choosing an answer, predicting output, filling a blank or ordering code. Hints open on request. The local screen supports hiding the hint again.
- Replaced fixed-width blanks with inline code that wraps. Long tokens, quoted blanks and namespace-qualified blanks such as `std::___` now show the choice in context. Screen readers receive the code with the current answer or blank.
- Extended connected Save & leave to retain an unchecked selection or rearranged line order and restore it on resume. The exit sheet explains whether the learner returns to that answer or advances after grading. Connected sessions use a 24-hour window from the start of the round.
- Added server checks for session ownership, expiry, current question, answer format and order validity. Stale drafts are rejected. Grading clears the draft. The existing local save behavior remains subject to Lab's temporary storage.

### Scrolling and map clearance

- Extended the scrolling area behind the stats and menu, made the app bar transparent and added gradual fades at both edges. Kept space for the first and last lessons using the actual safe insets and bar heights.
- Repositioned islands and reserved clearance for tile borders, shadows and the Play now label. The initial straight connectors were superseded in v1.0.11.

**Checks** — 59 Flutter tests and 11 backend tests passed. Analysis reported no issues. Firebase emulator checks covered draft ownership, stale saves, ordering and clearing answers after grading. Render checks covered 320, 393 and 430 logical pixels, including large text. The signed build was verified.

[Question](checks/v1.0.10/ui11-393-blank.png) · [Walkthrough](checks/v1.0.10/ui11-393-walk.png) · [Scrolling map](checks/v1.0.10/ui11-393-mid.png)

## v1.0.11+12 · Final map pass

- Replaced straight connectors with quadratic Bézier arcs below turning islands and cubic S-curves between rows. Incoming and outgoing dots use separate sides at turns.
- Varied bends using the bay number, lesson identity and segment index. The same route stays in place when the learner scrolls, returns or relaunches.
- Spaced dots by distance along the curve and constrained bend angles. The route avoids island bodies, shadows, the active label, progress text, other dots and the mascot.
- Increased the six-island drawing area from 351 to 449 design units, about 28%. Increased spacing after each header from 22 to 32 and before the following bay from 38 to 48. Moved the progress text and mascot for the taller layout.
- Adjusted shorter bays independently. Checked every count from one through six, including the final three-lesson bay.
- Added ongoing tests for route variation and stability, spacing, curvature, sharp turns, overlap and scrolling behind both bars. Synchronized the project version with the developer box and Lab copies.

**Checks** — 60 Flutter tests passed. Analysis reported no issues. A separate 5,000-seed layout check found a maximum turn of about 40.2° and minimum dot-center spacing of about 14.2 design units for 9-unit dots. Flutter renders were reviewed at 320, 393 and 430 logical pixels. The installed bundle reported 1.0.11, build 12, and the process stayed running after launch. Visual checks used Flutter renders.

[First bay](checks/v1.0.11/ui12-393-home.png) · [Full bay](checks/v1.0.11/ui12-393-third.png) · [Between bays](checks/v1.0.11/ui12-393-mid.png) · [Final bay](checks/v1.0.11/ui12-393-end.png)

## Evidence and limits

- [Earlier verification records](verification.md) · [Connected app status](connected-implementation-status.md) · [Map and lesson regression tests](../test/scroll_and_code_test.dart) · [Campaign tests](../test/campaign_test.dart)
- The session history establishes the release order. The appendix compares the current files against an older preserved 51-lesson snapshot. A complete v1.0.8 source snapshot was unavailable for a line-by-line comparison.
- A live classroom deployment, arbitrary C++ execution, new boss levels and additional units were outside these completed changes. No new app build was made for this report.

