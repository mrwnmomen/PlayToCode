# PlayToCode versioning

For each new app iteration, increment the patch version and build number in
`pubspec.yaml` once, unless the user specifies a different version. Keep
`labVersion` in `lib/dev_main.dart` identical so the Lab header shows the
current version. Sync both values to any separate Lab checkout used to run
the app. Verify they match before handing off the iteration and mention
the version in the final reply. Relaunching an unchanged build does not
count as a new iteration.
