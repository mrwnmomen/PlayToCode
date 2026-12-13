# Run the connected app locally

From `PlayToCodeFlutter/backend`:

```
npm ci
npx firebase emulators:start --project demo-playtocode --only auth,firestore,functions,hosting,storage
```

The instructor dashboard is http://127.0.0.1:5055 and the emulator console is http://127.0.0.1:4000.

From `PlayToCodeFlutter`:

```
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8082
```

The default development client uses the demo emulators. Android emulators need `--dart-define=EMULATOR_HOST=10.0.2.2`. A physical phone needs the computer's reachable LAN address and emulator listen-host configuration; never expose emulators publicly.

Create student and instructor accounts through the learner app. Grant an instructor role only from the trusted administrator shell:

```
FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 node src/admin.mjs demo-playtocode instructor@example.com
```

Run that command from backend. Use the email of the account you just created. The dashboard defaults to the local demo settings and authenticates against the emulator. No service-account credential belongs in the dashboard or Flutter app.

## Cloud setup still required

Create a Firebase project and register web, Android and iOS apps; enable email/password Authentication and Firestore. Configure public Firebase app settings using build definitions. Set `USE_FIREBASE_EMULATORS=false`, `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID` and `API_URL`. These Firebase client settings identify the app; permissions are enforced by authentication and the backend. Never put admin credentials in client configuration.

Set backend `ALLOWED_ORIGINS` to exact deployed student/instructor origins. Use trusted admin credentials to grant instructor roles. Update `.firebaserc` and hosting targets to the real project. Functions deployment may require a billing-enabled plan; no paid plan has been activated.

Do not deploy the demo configuration. Check the implementation status document and finish its release gates first.

## Prepare a concrete production bundle

Copy `docs/firebase-client.example.json` outside version control, replace every value with the real project's **public client configuration**, and create two Firebase Hosting sites in that project (one student, one instructor). Enable Storage as well as Authentication and Firestore. Then run:

```
node tools/prepare_release.mjs /absolute/path/to/firebase-client.json
```

This creates `.release/web-defines.json`, a configured instructor dashboard, reviewed backend environment settings and `firebase.production.json`. It does not deploy or activate billing. The generated README contains the exact build and deploy commands. Build with `node tools/build_release.mjs` from the project root (set `FLUTTER_BIN` to your installed Flutter executable if needed). This records the production configuration and hashes of both web clients. Hosting predeploy checks reject a missing record, emulator configuration or files changed after that build; rebuild after preparing different settings. Use the actual Storage bucket name from Firebase, since newer projects commonly use a `firebasestorage.app` name.

Add both Hosting domains to Authentication's authorized domains. Review/reset email templates and the support email. Create the first instructor account normally, then grant its role with `backend/src/admin.mjs` using trusted administrator credentials. Client-side sign-up must never grant itself an instructor role.

For iOS/Android register the real bundle/application identifiers and use the matching platform app ID/API key in build definitions. The web app ID is for web builds only. Build signing, distribution certificates and store submission are separate release steps.

Do not place service-account JSON, private keys or real user passwords in client settings. Public Firebase configuration is not an authorization mechanism; the API and deny-by-default database/storage rules enforce access.

## Local state persistence

The launcher now exports emulator state to `.local/emulator-state` on graceful shutdown and imports it on the next launch. This directory is ignored by Git. Stop with Control+C and allow export to finish; force-killing the process or deleting that directory can lose local test accounts and progress. Production Firebase accounts are separate.
