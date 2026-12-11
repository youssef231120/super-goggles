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
   npm.cmd install -g firebase-tools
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

8. Configure the Gemini backend before using AI features (details below).
9. Run `flutter run -d emulator-5554`.

The `users/{uid}` profile document is keyed by Firebase Authentication UID.
Firestore stores server-managed `createdAt` and `updatedAt` timestamps.
An app-private local cache may serve the last successfully synced profile while
offline; failed cloud writes remain visible as unsynced errors.
The profile screen also labels cached profile data when Firebase is unreachable.

## AI assistant, flashcards, and quizzes

The AI assistant uses a Firebase Functions v2 callable endpoint and the Gemini
API. The Flutter app contains no provider key. The function requires a Firebase
authenticated user, verifies ownership of the selected subject and material,
and limits each account to 30 AI requests per UTC day. AI material processing
currently accepts PDF attachments up to 10 MB; unsupported or missing files
produce an explicit error. Chat history, flashcards, quizzes, and quiz attempts
are stored under `users/{uid}` in their own collections. Deploy the updated
owner-only Firestore rules together with the function.

The backend currently uses the stable Gemini 4 Hydrogen model. Review the
provider's current pricing and data-use terms before deployment; use a paid
Gemini API tier for production study material that should not be used to
improve Google's products.

Cloud Functions deployment requires Node.js 22, Firebase CLI authentication,
the Cloud Functions and Secret Manager APIs, and a Firebase project on the
Blaze plan. From the project root:

```powershell
npm.cmd --prefix functions install
firebase functions:secrets:set GEMINI_API_KEY --project=YOUR_FIREBASE_PROJECT_ID
firebase deploy --project=YOUR_FIREBASE_PROJECT_ID --only functions,firestore:rules
```

Enter the Gemini API key only in the Firebase Secret Manager prompt. Do not put
it in Flutter configuration, source files, or `.env` files. The function reads
PDF bytes from the authenticated user's Firebase Storage path; file contents
are sent to Gemini only when the user explicitly requests a summary, practice
questions, flashcards, or a quiz.

## Development

```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
npm.cmd --prefix functions test
firebase emulators:exec --project=demo-smart-student-planner --only=firestore "npm.cmd --prefix functions run test:rules"
```

The app is localized in English and Arabic and supports light, dark, and system
themes. English uses the bundled Inter typeface and Arabic uses Cairo.
Language, theme, and onboarding completion are persisted locally.
