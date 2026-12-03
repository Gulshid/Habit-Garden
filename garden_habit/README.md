# Habit Garden 🌱

A habit tracker where every habit grows into a plant. Water it daily to help it grow. Miss days and it wilts.

Version 1.3.0

## Features

**First run**
- Animated splash screen: a seed grows into a plant while the wordmark fades in.
- Four-page onboarding with live plant illustrations that demonstrate the mechanics.
- Onboarding shows once, and can be replayed from Settings.

**Plants and mechanics**
- Five growth stages drawn with a custom `CustomPainter`. Leaves brown and droop as health drops, and plants bloom at maturity.
- A vitality score based on the last seven days. Today isn't penalized until the day ends.
- Milestone celebrations when a plant reaches a new growth stage.
- Current and longest streaks, a weekly completion rate, and total waterings.

**Garden management**
- Garden health score and daily progress on the home screen.
- Create, edit (rename and recolor), and remove habits. Edits keep history.
- Undo for deletes, shown in a snackbar.

**Insights**
- 30-day chart of the share of habits watered each day, drawn with a custom bar chart.
- Summary tiles for total waterings and best streak.
- A "Most watered" leaderboard.

**Settings**
- Appearance: system, light, or dark theme, saved across launches.
- Backup: copy your garden as versioned JSON to the clipboard, and restore it from pasted text. Restores are validated and require confirmation.
- Replay introduction.

**Accessibility and quality**
- Respects the system "reduce motion" setting for splash and onboarding animations.
- Semantic labels on cards, health indicators, and color options.
- Heatmap cells have tooltips.
- Load-failure protection: if saved data can't be read, the app refuses to overwrite it.

## Architecture

```
lib/
├── main.dart                          Loads data and settings, sets up the app
├── models/
│   ├── habit.dart                     Habit domain model: stages, streaks, vitality
│   └── garden_insights.dart           Pure-Dart analytics over the garden
├── services/
│   ├── habit_repository.dart          Habit persistence
│   ├── backup_codec.dart              Versioned, validated backup format
│   └── app_settings.dart              Onboarding flag and theme mode
├── state/garden_controller.dart       ChangeNotifier: CRUD, undo, restore, health
├── theme/
│   ├── app_theme.dart                 Light and dark themes, palette
│   └── app_routes.dart                Shared fade transition
├── widgets/
│   ├── plant_painter.dart             Plant CustomPainter
│   ├── plant_card.dart                Animated grid tile
│   ├── rate_chart.dart                Bar chart CustomPainter
│   ├── habit_sheet.dart               Create and edit form
│   └── habit_actions.dart             Confirm-delete and undo flow
└── screens/
    ├── splash_screen.dart             Animated launch
    ├── onboarding_screen.dart         Introduction
    ├── garden_screen.dart             Home
    ├── habit_detail_screen.dart       Per-habit stats and heatmap
    ├── insights_screen.dart           Garden-wide analytics
    └── settings_screen.dart           Appearance, backup, about
```

## Getting started

```bash
flutter pub get
flutter test
flutter run
```

Requires Flutter 3.27 or later (for `Color.withValues` and `MediaQuery.disableAnimationsOf`).

## Roadmap

- Local notifications for daily reminders
- Home-screen widget
- Cloud sync via Firebase or Supabase, replacing `HabitRepository`
- Streak freezes that protect a streak on a missed day
- Unlockable plant species based on total waterings
