# Habit Tracker

A habit tracker that looks like a paper tracker: each habit is a row of the last 7 days, and you tap today's square when you've done it.

**Built with:** Flutter · Dart · Riverpod (state) · Hive (offline storage on the device) · Google Fonts

## Features
- Add habits with an emoji and a colour, or pick a suggestion
- Tap any of the last 7 days to check it off; today's square is larger
- Current streak, best streak and 30-day completion rate
- 10-week calendar on each habit; tap a past day to fix a missed check-in
- Works fully offline; data is stored on the device with Hive
- Light and dark mode

## Structure
```
lib/
  models/habit.dart          Habit + streak logic (pure Dart, unit-tested)
  data/habit_repository.dart Hive storage
  providers/                 Riverpod Notifier + derived providers
  screens/ widgets/          UI
  theme.dart                 Colours and type
test/habit_test.dart         Model + notifier tests (uses a temp Hive box)
```

## Run
```
flutter create . --platforms=android,ios   # first time only: adds platform folders
flutter pub get
flutter test
flutter run
```
