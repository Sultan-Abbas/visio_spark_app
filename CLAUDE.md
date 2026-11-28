# CLAUDE.md

Rules for working in this repository. The project is **Campus Navigator** (VisioSpark 2026); the brief is `Campus_Navigator_Task_Sheet_VisioSpark2026'.pdf`.

## Repository layout

| Folder | What it is |
|---|---|
| `admin_app/` | Flutter Admin App: manage sections, locations and routes |
| `user_app/` | Flutter User/Visitor App: browse, search, view details, navigate |
| `backend/` | FastAPI + SQLAlchemy (async) on Supabase Postgres; serves both apps |

Each folder has its own `README.md` and `.gitignore`.

## Backend

The backend is **one** FastAPI service on **one** Supabase Postgres database, so an admin's
write is immediately readable by the User App. Both apps call it over HTTP; neither ever holds
database credentials. `docs/backend.md` is the contract: its field names must match exactly.

Connect through Supabase's **session-mode pooler** (`aws-1-<region>.pooler.supabase.com`,
port 5432, user `postgres.<project-ref>`). The direct `db.<project-ref>.supabase.co` host is
IPv6-only and unreachable from most networks. Credentials live in `backend/.env`, never committed.

Planned deployment: Render, with the `DB_*` values set as environment variables there.

## Workflow rules

1. **Ask before writing anything.** Before creating or changing any file, describe what you plan to write and wait for the user's approval.
2. **Every feature is committed and pushed.** When a feature is finished:
   - Add an entry to the root `CHANGELOG.md` (date, app, what changed).
   - Update the `README.md` of the app or folder that changed.
   - Commit the code and the Markdown together, then push to GitHub (`origin main`).
3. **Keep `.gitignore` to the core.** Commit only source and config. Ignore anything that `flutter pub get`, `flutter run` or a build regenerates (`.dart_tool/`, `build/`, plugin files, caches), plus secrets (`.env`, keystores, `key.properties`).

## Consistency

Both apps must use the same colors, visual style, section names and terms, as the brief requires.
