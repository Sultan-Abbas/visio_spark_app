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
| Data source | `lib/data/api_repository.dart` (backend); `sample_repository.dart` with `SAMPLE_DATA=true` |
| Look | `lib/theme.dart` (Mint Signal, identical in both apps) |
| Error screens | `lib/widgets/error_view.dart` |

## Run

```sh
flutter pub get
flutter run
```

In Chrome, against the backend on this computer (start it first, see `backend/README.md`):

```sh
flutter run -d chrome --web-port 5002
```

Against the deployed backend: add `--dart-define=API_URL=https://<service>.onrender.com`.
From an Android emulator to this computer: `--dart-define=API_URL=http://10.0.2.2:8000`.
Without any backend: add `--dart-define=SAMPLE_DATA=true`.

On Android, press Back twice on the home screen to exit.
