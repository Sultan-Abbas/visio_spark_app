# Changelog

Each feature gets an entry here when it is committed and pushed. Newest first.

## 2026-11-28

- **admin_app:** Added admin sign-in against the backend's `/auth/login`. The login screen opens first; the token is kept on the device (12 hours), checked with `/auth/me` at start-up, and sent as `Authorization: Bearer` with every save. A rejected token returns to the login screen with "Your session has expired". The avatar shows the admin's initials and a Sign out option. Sample-data mode skips sign-in.
- **backend:** Created the first admin account (`sultan`) in Supabase with `python -m app.create_admin`. On Fly, set a random `JWT_SECRET` and `REQUIRE_AUTH=true`, so saving now needs a signed-in admin while reading stays open for the User App.

- **backend:** Added admin login: an `admin_users` table with bcrypt-hashed passwords, `POST /auth/login` returning a JWT, `GET /auth/me` to check a saved token, `GET /auth/status`, and `python -m app.create_admin` to add one. Every write endpoint is guarded, but only once `REQUIRE_AUTH=true`; it is off by default so the Admin App keeps working until its login screen exists. Reading is always open for the User App. **Not yet tested against the database.**
- **backend:** Added admin login: an `admin_users` table with bcrypt-hashed passwords, `POST /auth/login` returning a JWT, `GET /auth/me` to check a saved token, `GET /auth/status`, and `python -m app.create_admin` to add one. Every write endpoint is guarded, but only once `REQUIRE_AUTH=true`; it is off by default so the Admin App keeps working until its login screen exists. Reading is always open for the User App. Verified against the live database with the flag both off and on: a wrong password is refused, an expired or missing token is refused, reads stay open, and writes need the token only once enforcement is on.

- **user_app:** Added the bottom navigation bar from the design: Home, Search (a dedicated search page with suggestions) and Saved (bookmarked places, kept on the device with `shared_preferences`; the tab shows a count). Location details have a bookmark button. Section, details and navigation pages open full screen above the tabs.

- **user_app:** Made Home specific to the campus: a subtitle about COMSATS Wah's rooms, labs, exam halls and offices with walking directions; live place and section counts; a "Browse by section" heading; and a three-step "How it works" guide.
- **admin_app:** Dashboard now says what it is for: setting up sections, places and routes that appear in the visitor app.

- **admin_app / user_app:** Added dark mode. Both apps follow the phone's setting, and a sun/moon button (Admin: every page header; User: Home) switches it for the session. Brand colours stay the same; backgrounds, cards, text, borders and section tints have dark versions (`AppColors` in `lib/theme.dart`, `ThemeController` in `lib/theme_controller.dart`).

- **admin_app:** Matched the Mint Signal admin board. New **Dashboard** tab (section and location totals, routes-recorded progress, Quick actions: + Section, + Location, Record route, and Needs attention with a Fix link for locations without a route). Section rows with a Rename link and delete button; a redesigned delete dialog (Cancel and red Delete side by side, "This cannot be undone"); an inline map in the location form (tap to drop the pin, Full screen option, Save location fixed at the bottom); and a full-screen route editor with a floating "Route to ..." card, a REC badge, and Stop GPS recording / Add waypoint / Save route buttons. "Add waypoint" adds the phone's current position once.
- **user_app:** Restyled Location details: map header, teal section, building and floor label, fact tiles and the indoor steps.

- **backend:** Deployed on Fly.io at `https://visio-spark-app.fly.dev`. Fixed the Fly secrets, which had been entered with a misspelled name (`Db_Passsword`), so the app crashed on start; they are now `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`.
- **admin_app / user_app:** Turned off Kotlin incremental compilation (`kotlin.incremental=false` in `android/gradle.properties`); with the project on D: and the pub cache on C:, Android builds failed with "Could not close incremental caches". Release APKs now build against the Fly backend.

- **backend:** Matched `fly.toml` to the app created by `fly launch`: `visio-spark-app` in Singapore with 1 GB, keeping the `/health` check.

- **backend:** Added `fly.toml` for deploying to Fly.io in Tokyo (next to the Supabase database), with a `/health` check and auto stop/start; deploy steps in the backend README. The Dockerfile needed no changes, and the image was checked to contain no `.env` file.

- **user_app:** Added `test/backend_flow_test.dart`, an end-to-end check against a running backend: the admin creates a section, a routed location and renames, and the user loads, searches, gets directions and sees the changes; it cleans up after itself. Passed against the Docker backend on Supabase. Run with `API_URL=http://localhost:8000 flutter test test/backend_flow_test.dart`.

- **Repo:** Added `app.env.example`: the apps' settings (`API_URL`, `SAMPLE_DATA`), passed with `--dart-define-from-file=../app.env`. The local `app.env` is git-ignored. Debug Android builds may now call an `http://` backend on this computer. Verified the backend in Docker against Supabase: every create, rename, update and delete the Admin App makes, including the cascades.

- **admin_app / user_app:** Connected both apps to the FastAPI backend through `ApiRepository` (`lib/data/api_repository.dart`). The backend address comes from `--dart-define=API_URL=...` (default `http://localhost:8000`); `--dart-define=SAMPLE_DATA=true` switches back to the built-in sample data.

- **backend:** Realigned the tables and endpoints to `docs/backend.md`, so the apps can read them: sections gained `color` and `icon`, locations use `lat`/`lng` and `linked_node_id`, and the per-location routes table was replaced by the shared waypoint network (`path_nodes`, `path_edges`) with `GET /path-network`. Ids are sent as strings to match the apps' Dart models. Deleting a waypoint now removes its walkways and unlinks the locations that ended there. Verified against the live database.

- **admin_app / user_app:** Moved state management to `provider`. `CampusStore` (and Recent places in the User App) is provided once in `main.dart`; screens use `context.watch` to redraw and `context.read` for actions, and routes pass only ids.

- **admin_app / user_app:** Added error screens in the Mint Signal style: "Can't reach campus data" with Try again, "Page not found" for unknown links, and "No longer available" for deleted sections and locations. Pages opened straight from a link now wait for the data instead of showing an error.
- **user_app:** Redesigned Home (headline, search, colour section tiles, Recent places) and Navigation (full-screen map, floating next-turn card, draggable details card with start-point chips and directions) to match the design.

- **admin_app / user_app:** Applied the "Mint Signal" design from `theme/`: teal and mint palette, Plus Jakarta Sans font, rounded cards, inputs and buttons, section colour badges, and matching map colours (teal routes, orange destination). Moved navigation to `go_router`, with URL paths for every screen.

- **backend:** Added a `Dockerfile` and `.dockerignore` so the service can be deployed to Render, with the deploy steps in the backend README.

- **backend:** Chose FastAPI with SQLAlchemy (async) on the team's Supabase Postgres database. Added sections, locations and routes with full create, read, update and delete, search by name, room or teacher, CORS for the apps, and a sample-data script (3 sections x 2 locations). Verified against the live database. Connects through the session-mode pooler because Supabase's direct host is IPv6-only. Next: realign the tables to the waypoint network in `docs/backend.md`.

- **admin_app / user_app:** Added web support so both apps run in Chrome. On the home screen, Back now needs two presses to exit ("Press back again to exit"), on Android.

- **user_app:** Browse by section, search by name, room or teacher, view location details with a map, and navigate from Main Gate or the current location with a route line and written steps. Uses in-memory sample data.

- **admin_app:** Manage routes: draw a route by tapping waypoints or recording GPS, link it to a location, preview it from Main Gate with its length, and name, move or delete waypoints. Locations gained an optional `linked_node_id`.
- **admin_app:** Manage locations: add, edit and delete within a section, with a section filter, coordinates pasted from Google Maps or picked on the campus map, and indoor steps.
- **admin_app:** Manage sections: create (suggested types in a dropdown, or a custom name), rename, and delete with confirmation. Added the shared theme, data models, repository interface with in-memory sample data, map packages and location permissions.
- **Docs:** Updated `data-model.md`, `admin-app.md` and `navigation.md` to the shared waypoint network, so they match `backend.md`. Ignored local WhatsApp screenshots in git.
- **Docs:** Added `docs/backend.md`, a guide for the backend team member covering tables, rules, sample data and the app data interface.
- **Docs:** Added `docs/` with the screen plans for both apps, the shared data model, the navigation approach and the Google Maps key setup. Linked them from the READMEs.
- **Repo:** Added `.gitattributes` so PDFs, images, fonts and jars are stored as binary. Re-committed the task sheet PDF without line-ending changes.
- **Repo:** Added `backend/` to the root README. Committed the task sheet PDF and the Supabase agent skills (`.agents/`, `.claude/skills/`, `skills-lock.json`).
- **Repo:** Added `CLAUDE.md` with the workflow rules, this changelog, and the `backend/` folder (README and `.gitignore`).
- **admin_app / user_app:** Replaced the default Flutter READMEs and added env and secret files to each `.gitignore`.
- **Repo:** Added the root `.gitignore`.
- **admin_app / user_app:** Created the two Flutter projects (Android and iOS).
