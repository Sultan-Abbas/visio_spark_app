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
| Look | `lib/theme.dart` (Mint Signal, light and dark, identical in both apps); `lib/theme_controller.dart` switches modes |
| Error screens | `lib/widgets/error_view.dart` |

## Run

```sh
flutter pub get
flutter run
```

In Chrome, against the backend on this computer (start it first, see `backend/README.md`):

```sh
cp ../app.env.example ../app.env   # once; then edit API_URL
flutter run -d chrome --web-port 5002 --dart-define-from-file=../app.env
```

`app.env` sets `API_URL` (where the backend is) and `SAMPLE_DATA` (`true` = no backend). Its comments list the address to use for Chrome, an Android emulator, a phone on Wi-Fi and Render. It is compiled into the app, so it must never hold secrets; the database password lives only in `backend/.env`.

On Android, press Back twice on the home screen to exit.
