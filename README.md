# FitTrack

A fitness tracker built with Flutter and Firebase. Log a workout in a few taps,
follow your daily goals and see how your week and month are going.

## Features

- **Accounts:** email and password or Google sign-in, password reset, "Remember me"
- **Workout log:** 8 activity types, with calories and steps estimated from the duration
- **Daily goals:** your own targets for steps, calories, active minutes and weekly workouts
- **Progress:** weekly and monthly charts, calorie trend and achievements
- **History:** filter by activity type, swipe to delete
- **In-app notifications:** goal celebrations, an evening reminder and a Sunday summary
- **Dark mode**, saved to your account
- **Support:** in-app tickets or email

## Tech stack

| Area | Used |
| --- | --- |
| UI | Flutter (Material 3), Google Fonts, charts drawn with custom widgets |
| State, routing, DI | GetX |
| Backend | Firebase Authentication, Cloud Firestore |
| On-device settings | shared_preferences |

## Architecture

MVVM, with one folder per feature:

```
lib/
  core/      theme, routes, shared widgets, helpers
  data/      models, services (Firebase), repositories
  modules/   splash, onboarding, auth, dashboard
             each with bindings, viewmodels and views
```

Views only talk to view models, view models to repositories, and repositories to
the Firebase services. All totals (today, week, month) are calculated from the list
of logged workouts in `DailyGoalModel.fromActivities`, so they cannot get out of step.

## Getting started

Requires Flutter 3.35 or newer.

```bash
flutter pub get
flutter run
```

To use your own Firebase project:

1. Run `flutterfire configure` to create `lib/firebase_options.dart` and
   `android/app/google-services.json`.
2. Enable **Email/Password** and **Google** under Authentication > Sign-in method.
3. For Google sign-in on Android, add your SHA-1 fingerprint in the Firebase project settings.
4. Publish the security rules: `firebase deploy --only firestore:rules`.

## Tests

```bash
flutter test
```
