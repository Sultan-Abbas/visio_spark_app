# Campus Navigator: Admin App

The Flutter app admins use to set up campus data for the User/Visitor App.

## Features

| Feature | Status |
|---|---|
| Manage sections (create, rename, delete) | Done (sample data, no backend yet) |
| Manage locations (add, edit, delete) | Done (sample data, no backend yet) |
| Manage routes (record GPS or add waypoints) | Done (sample data, no backend yet) |

Screens and details: [docs/admin-app.md](../docs/admin-app.md). All docs: [docs/](../docs/README.md).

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

In Chrome: `flutter run -d chrome --web-port 5001`

On Android, press Back twice on the home screen to exit.
