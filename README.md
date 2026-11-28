# Smart Student Planner

## Firebase setup

The app uses Firebase Authentication (Email/Password) and Cloud Firestore.
Firebase credentials and project identifiers are intentionally not committed.
The Android app requires a real Firebase configuration; it does not fall back
to local or fake authentication. Android builds fail if the configuration file
is missing.

1. Create a Firebase project in the Firebase console.
2. Register the Android app with package ID
   `com.smartstudentplanner.smart_student_planner`.
   The iOS bundle ID is `com.smartstudentplanner.smartStudentPlanner`.
3. Enable **Authentication → Sign-in method → Email/Password**.
4. Create a **Cloud Firestore** database in the region you choose.
5. Install and authenticate the Firebase CLI, then install FlutterFire CLI:

   ```powershell
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```

6. From the project root, configure the Firebase project and choose the
   Android (and, if needed, iOS) platforms:

   ```powershell
   flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
   ```

   For Android, make sure `android/app/google-services.json` is generated and
   contains a client whose package name is
   `com.smartstudentplanner.smart_student_planner`.
   The Google Services Gradle plugin is required by the Android build.
   For iOS, make sure `ios/Runner/GoogleService-Info.plist` is generated.
7. Deploy the included owner-only Firestore rules:

   ```powershell
   firebase deploy --project=YOUR_FIREBASE_PROJECT_ID --only firestore:rules
   ```

8. Run `flutter run -d emulator-5554`.

The `users/{uid}` profile document is keyed by Firebase Authentication UID.
Firestore stores server-managed `createdAt` and `updatedAt` timestamps.
An app-private local cache may serve the last successfully synced profile while
offline; failed cloud writes remain visible as unsynced errors.
The profile screen also labels cached profile data when Firebase is unreachable.

## Development

```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

The app is localized in English and Arabic and supports light, dark, and system
themes. Language, theme, and onboarding completion are persisted locally.
