# Campus Navigator Docs

Documentation for the Campus Navigator apps (VisioSpark 2026). The campus is **COMSATS University Islamabad, Wah Campus, Wah Cantt, Pakistan**.

| Doc | What's in it |
|---|---|
| [admin-app.md](admin-app.md) | Admin App features and its 6 screens |
| [user-app.md](user-app.md) | User/Visitor App features and its 5 screens |
| [backend.md](backend.md) | What the backend must build: tables, rules, sample data, and why the map itself doesn't need it |
| [data-model.md](data-model.md) | The section, location and route data both apps share |
| [navigation.md](navigation.md) | How we guide users to a room: map route outdoors, text steps indoors |
| [google-maps-setup.md](google-maps-setup.md) | Not used (the apps use OpenStreetMap); kept in case the team switches |

## Design

Both apps follow the "Mint Signal" boards in [`/theme`](../theme). Colours and component styles live in each app's `lib/theme.dart`; keep the two copies identical.

## Core flow (from the brief)

Admin creates a section → adds a location and route → user opens that section → selects the location → views details → starts navigation.

## Open decisions

- **Backend:** FastAPI on Supabase Postgres (`backend/`), connected to both apps, deployed on Fly.io at `https://visio-spark-app.fly.dev`.
