# Campus Navigator: User/Visitor App

The Flutter app students and visitors use to find campus locations.

## Features

| Feature | Status |
|---|---|
| Browse locations by section | Done (sample data, no backend yet) |
| Search by name | Done (sample data, no backend yet) |
| View location details | Done (sample data, no backend yet) |
| Map-based navigation to a destination | Done (sample data, no backend yet) |

Screens and details: [docs/user-app.md](../docs/user-app.md). All docs: [docs/](../docs/README.md).

## Code structure

| Part | Where |
|---|---|
| State | `provider`: `CampusStore` is provided in `lib/main.dart`; screens call `context.watch<CampusStore>()` |
| Navigation | `go_router`: paths in `lib/router.dart` (`AppRoutes`) |
| Data source | `lib/data/`: `SampleRepository` now, the backend later |
| Look | `lib/theme.dart` (Mint Signal, identical in both apps) |
| Error screens | `lib/widgets/error_view.dart` |

## Run

```sh
flutter pub get
flutter run
```

In Chrome: `flutter run -d chrome --web-port 5002`

On Android, press Back twice on the home screen to exit.
