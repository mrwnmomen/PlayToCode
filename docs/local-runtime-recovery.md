# Local runtime recovery

The temporary preview and emulator state were cleared. The connected web release was rebuilt, Firebase services restored from a local folder outside iCloud, and the instructor/student test accounts reseeded. Backend integration passed again.

The launcher now prepares a coherent snapshot of service sources under ~/Developer/PlayToCodeLocalRuntime, installs pinned dependencies only when the lockfile changes, and saves emulator state under .local/emulator-state. If iCloud prevents reading source files, it can use an intact saved runtime, with an explicit warning that new edits have not synchronized. It rejects a damaged cache. The snapshot helper's regression test covers these cases.

A persistent export of Authentication, Firestore and Storage succeeded. Do not delete .local/emulator-state if you want to keep local test accounts. Stop local services gracefully so the final export can finish.

No cloud project was created and no production deployment took place. Native builds still require more free disk space and real platform configuration. See connected-implementation-status.md for the current limits.
