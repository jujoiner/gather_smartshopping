# Gather Smart Shopping

Gather helps you organize shopping lists and recipes. Sign in or create an
account from the Profile tab to unlock the Lists and Recipes tabs. Lists and
recipes are currently stored in app memory, so they do not persist between
app runs.

## Run the app

### Requirements

- Flutter with a Dart SDK compatible with the constraint in `pubspec.yaml`
- A configured Firebase project and platform configuration in
  `lib/firebase_options.dart`
- Email/Password enabled under **Firebase Console > Authentication > Sign-in
  method**

If you are connecting a different Firebase project, install the Firebase CLI
and FlutterFire CLI, sign in, then configure the app from the project directory:

```shell
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

From the project directory, fetch dependencies and start the app:

```shell
flutter pub get
flutter devices
flutter run
```

To select a specific device, use `flutter run -d <device-id>` with an ID shown
by `flutter devices`.
