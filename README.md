# Lab 2 - Recipes

A Flutter app for browsing meal categories, searching for dishes and reading
recipes from [TheMealDB](https://www.themealdb.com/api.php). The home screen
shows the categories. Meal searches use `search.php` and limit results to the
selected category. The details screen shows ingredients, instructions and a
YouTube link when available. The link opens outside the app. A random recipe
can be opened from the AppBar.

## Screenshots

Screenshots of the app are available in the
[app_screenshots folder](./app_screenshots/).

## Getting Started

Flutter SDK is required. From the project root, run:

```sh
flutter pub get
flutter run
```

## Checks

```sh
flutter analyze
flutter test
```

The code is organized in `lib/models`, `lib/screens`, `lib/services` and
`lib/widgets`.
