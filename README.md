# Study Planner

A Flutter mobile app for managing coursework deadlines, weekly study goals and progress.
Built for LDSCI6206 Fundamentals of Software Engineering (AE2), Northeastern University London.

## Versions

| Tool | Version |
|---|---|
| Flutter | 3.50.2 (stable) |
| Dart | 3.14.2 |
| Target platform | Android (tested on an Android emulator) |

## Features

**Student**
- Register, log in and log out
- Create tasks with a title, module and due date
- See tasks sorted by due date, with overdue tasks highlighted
- Edit and delete tasks, mark tasks as complete
- Set a weekly goal (tasks per week) and see progress towards it

**Admin**
- Create, rename and delete module categories that students pick from

## Architecture

- **UI:** screens and widgets in `lib/screens` and `lib/widgets`
- **State:** `ChangeNotifier` classes in `lib/providers`, shared with the `provider` package
- **Data:** Repository pattern in `lib/repositories`. Each repository is an abstract class with a Firestore version, so tests can use fakes.
- **Backend:** Firebase Authentication (email and password) and Cloud Firestore

Firestore collections: `users`, `tasks`, `categories`. Security rules are in `firestore.rules`.

## Setup

1. Install Flutter (see versions above) and Android Studio with an Android emulator.
2. Clone the repository and get packages:
   ```bash
   git clone https://github.com/KVN-MSG/study_planner.git
   cd study_planner
   flutter pub get
   ```
3. Connect Firebase (only needed once per machine):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Choose the group's Firebase project and the Android platform. This replaces `lib/firebase_options.dart`.
4. In the Firebase console:
   - Authentication > Sign-in method > enable **Email/Password**
   - Firestore Database > create a database
   - Firestore Database > Rules > paste `firestore.rules` and publish

## Running the app

**On an emulator**
1. Open Android Studio > Device Manager and start a virtual device.
2. Run `flutter devices` to check it is listed.
3. Run `flutter run`.

**On a physical Android phone**
1. Turn on Developer options and USB debugging on the phone.
2. Connect it with a USB cable and accept the prompt on the phone.
3. Run `flutter run`.

## Creating an admin account

Every new account is a student. To make an admin:
1. Register a normal account in the app.
2. In the Firebase console, open Firestore > `users` > that user's document.
3. Change the `role` field from `student` to `admin`.
4. Log out and log back in.

## Tests

```bash
flutter test
```

Unit tests are in `test/`. They follow Arrange-Act-Assert and use fake repositories instead of Firebase.
The same tests run on every push with GitHub Actions (`.github/workflows/flutter_test.yml`).

## AI use

AI use is recorded in `AI_LAB_NOTEBOOK.md`.
