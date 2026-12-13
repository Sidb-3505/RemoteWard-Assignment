# Feedback Collector (Flutter)

Google Sign-In (Firebase) → User Details → Bug Description → Media → Thank You (auto-redirect).
BLoC + get_it + sqflite + MediaStore (Downloads) + biometric-gated CSV export.

## Project structure
```
lib/
├── main.dart                  # Firebase init + DI + runApp
├── app.dart                   # MultiBlocProvider + MaterialApp
├── core/
│   ├── constants/             # app_strings.dart, app_dimens.dart
│   ├── theme/                 # app_colors.dart (ALL colours)  |  app_theme.dart (ThemeData light/dark)
│   ├── di/injection.dart      # get_it registrations
│   ├── router/                # app_routes.dart, app_router.dart (animated transitions)
│   ├── error/app_exception.dart
│   ├── utils/validators.dart
│   └── widgets/               # reusable UI: PrimaryButton, AppTextField, StepHeader, FadeSlideIn, AppSnackBar
├── data/
│   ├── models/                # AppUser, FeedbackEntry, MediaItem
│   ├── database/database_service.dart   # the ONLY file that touches SQLite
│   ├── services/              # auth, biometric, device info, media picker, MediaStore (platform channel)
│   ├── repositories/          # auth / feedback / export (orchestrate services)
│   └── export/csv_builder.dart
└── presentation/
    ├── auth/                  # AuthBloc + AuthGate
    ├── feedback/bloc/         # FeedbackFormBloc (draft shared by the 3 form screens)
    ├── export/bloc/           # ExportBloc (biometric -> build CSV -> save)
    └── screens/               # the 5 screens
android/.../MainActivity.kt    # MediaStore Downloads writer (MethodChannel)
```
Dependency rule: `presentation → data(repositories) → data(services)`. UI never touches services directly.

## Setup
1. `flutter create --org com.example --project-name user_feedback_app .`
   then copy this project's `lib/`, `pubspec.yaml`, `analysis_options.yaml` and
   `android/app/src/main/kotlin/.../MainActivity.kt` over the generated ones.
2. Firebase: create a project → add Android app (`com.example.user_feedback_app`) → add your
   **debug + release SHA-1** → enable **Authentication → Google** → download `google-services.json`
   into `android/app/`.
   Add the Google services Gradle plugin (`com.google.gms.google-services`) as the Firebase console instructs.
3. `AndroidManifest.xml` (inside `<manifest>`):
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.USE_BIOMETRIC"/>
   <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="28"/>
   ```
   and on `<application>` add `android:requestLegacyExternalStorage="false"` (optional, default).
4. `local_auth` needs an AppCompat launch theme. In `android/app/src/main/res/values/styles.xml` (and `values-night`)
   change the parent of `LaunchTheme` and `NormalTheme` to `Theme.AppCompat.Light.NoActionBar`.
5. `android/app/build.gradle`: `minSdkVersion 23` (or `flutter.minSdkVersion` if ≥ 23).
6. `flutter pub get && flutter run`

## Where files go
* Media: `Download/FeedbackApp/Media/FB_<timestamp>_<n>.<ext>`
* CSV:   `Download/FeedbackApp/Exports/feedback_export_<yyyyMMdd_HHmmss>.csv`
* CSV columns: Device Owner | User Details | Bug/Issue | User Device | Description and Media Links
