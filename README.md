# Habit Tracker

A habit tracker that works like a paper tracker: each habit is a row of the last 7 days, and you tap today's square when you've done it. Built with **Flutter**, **Riverpod** and **Hive**, and it works fully offline.

<p>
  <img src="docs/screenshots/home.png" width="230" alt="Home screen with four habits and their last 7 days">
  <img src="docs/screenshots/add.png" width="230" alt="New habit sheet with suggestions, icons and colours">
  <img src="docs/screenshots/detail.png" width="230" alt="Habit detail with streaks and a 10-week calendar">
  <img src="docs/screenshots/dark.png" width="230" alt="Home screen in dark mode">
</p>

## How to use it

### 1. See your day at a glance
The home screen shows today's date, a progress bar with one tick per habit, and every habit with its last 7 days. Today is the larger square on the right.

<img src="docs/screenshots/home.png" width="260" alt="Home screen">

### 2. Check off a habit
Tap today's square. It fills with the habit's colour and shows a tick, the progress bar moves, and the streak under the name goes up. Tap it again to undo. Forgot yesterday? Tap that day's square.

### 3. Add a habit
Tap **Add habit**. Type a name or tap a suggestion, pick an icon and a colour, then tap **Add habit**.

<img src="docs/screenshots/add.png" width="260" alt="New habit sheet">

### 4. See your history
Tap a habit's name to see your current streak, best streak, how often you did it in the last 30 days, and a 10-week calendar. Tap any past day to fix a missed check-in. Use the pencil to edit the habit, or the bin to delete it.

<img src="docs/screenshots/detail.png" width="260" alt="Habit detail screen">

### 5. Dark mode
The app follows your phone's light or dark setting.

<img src="docs/screenshots/dark.png" width="260" alt="Dark mode">

## Built with
| Area | Choice | Why |
|---|---|---|
| UI | Flutter, Material 3 | One codebase for Android and iOS |
| State | Riverpod (`Notifier`) | Testable state without `BuildContext` |
| Storage | Hive | Fast local storage, works offline |
| Fonts | Google Fonts (Bricolage Grotesque, Manrope) | |

## Project structure
```
lib/
  models/habit.dart           Habit model and streak logic (pure Dart)
  data/habit_repository.dart  Hive storage
  providers/                  Riverpod Notifier and derived providers
  screens/  widgets/          UI
  theme.dart                  Colours and type
test/habit_test.dart          Model and notifier tests (7 tests)
```

## Run it
```bash
flutter pub get
flutter test        # 7 tests
flutter run
```

## License
MIT
