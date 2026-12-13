# PlayToCode Cloud 1.0.19+20

Cloud uses `lib/cloud_main.dart` and the separate iOS identifier `org.playtocode.cloud.playtocode`. The offline Lab uses `lib/dev_main.dart` and `org.playtocode.lab.playtocode`. The separate builds can coexist when a developer slot is free. The default connected portal is a different client.

## Build

Save the Cloud registration’s Firebase iOS configuration as `.local/GoogleService-Info-Cloud.plist`. Put the Apple team identifier in `.local/cloud-team`. Neither file belongs in Git. Run the following from the project root on a Mac configured for Flutter and Xcode signing.

```sh
./tools/build_cloud_ios.sh
```

The script generates a temporary iOS project outside iCloud and prints the signed bundle path. Verify the app identifier before installing it.

### Replace the offline Lab in place

The installed 1.0.19+20 build uses the Lab identifier at the owner’s request because the phone has no free development slots. To reproduce this variant, provide the Lab registration’s plist at `.local/GoogleService-Info-Lab.plist` and run `./tools/build_cloud_ios.sh --replace-lab`. This replaces the offline Lab when installed. The original signed recovery archive is kept locally in `.local/lab-1.0.16-17`.

## Account and saves

Sign in or create an email account. Profile shows the account, sync status, verification email control and sign-out. Open Lab from the login screen or Profile. Lab has its own temporary learner. The bottom of each Lab tab lists changes.

The API authenticates the caller and stores Classic progress under their Firebase UID. Local changes are queued per account. The app restores the latest Classic save on login and startup. If a different device modified the save, choose which version to keep in Profile. Weekly previews and sandbox controls do not update this save. Classic saves are private, client-graded practice and cannot award classroom or league scores.

## Tests

```sh
flutter test test/cloud_lab_test.dart test/dev_lab_test.dart
```
