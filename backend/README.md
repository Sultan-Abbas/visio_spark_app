# Backend

Shared backend for the Campus Navigator Admin and User/Visitor apps.

**Tech:** FastAPI + SQLAlchemy (async) + asyncpg, on the team's Supabase Postgres database.

The tables and field names follow [../docs/backend.md](../docs/backend.md) exactly, because the
apps read them by those names. Ids are sent as **strings**, since the apps model every id as a
Dart `String`; incoming ids may be `"3"` or `3`.

## Run it

```sh
cd backend
python -m venv venv
venv/Scripts/python -m pip install -r requirements.txt   # macOS/Linux: venv/bin/python
cp .env.example .env                                     # then fill in the real values
venv/Scripts/python -m uvicorn app.main:app --reload --port 8000
```

Open http://127.0.0.1:8000/docs for the interactive API docs.

Load the sample data (3 sections x 2 locations) once the server has created the tables:

```sh
venv/Scripts/python -m app.seed
```

## Database connection

`.env` holds the Supabase credentials and is never committed. Copy `.env.example` and fill it in.

Use the **session-mode pooler** host (`aws-1-<region>.pooler.supabase.com`, port 5432,
user `postgres.<project-ref>`), not the direct `db.<project-ref>.supabase.co` host: direct
connections are IPv6-only, which most networks cannot reach.

## Deploy to Render

The apps need a public URL, so the backend runs on Render from the `Dockerfile` here.

1. On Render: **New → Web Service**, connect this repository.
2. **Root Directory:** `backend` — **Runtime:** Docker. Render reads the `Dockerfile` and
   passes in `PORT` itself, so leave the build and start commands empty.
3. Add the environment variables under **Environment** (same keys as `.env.example`):
   `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`. Never commit the real values.
4. Deploy, then check `https://<service>.onrender.com/health` returns `{"status":"ok"}`.
5. Point both apps at that URL.

Run the same image locally with:

```sh
docker build -t campus-navigator-backend backend
docker run --rm -p 8000:8000 --env-file backend/.env campus-navigator-backend
```

On Render's free plan the service sleeps when idle, so the first request after a pause is
slow. Open the URL a few minutes before the demo to wake it.

## Endpoints

| Method | Path | Purpose | App method |
|---|---|---|---|
| GET | `/health` | Check the server is up | |
| GET | `/sections` | Sections, ordered by `sort_order` | `getSections()` |
| POST | `/sections` | Create a section | `addSection()` |
| PUT | `/sections/{id}` | Rename or reorder a section | `renameSection()` |
| DELETE | `/sections/{id}` | Delete a section **and its locations** | `deleteSection()` |
| GET | `/locations?section_id=` | All locations, or one section's | `getLocations()` |
| GET | `/sections/{id}/locations` | Locations in one section | |
| GET | `/locations/search?q=` | Search name, room number and teacher name | |
| GET | `/locations/{id}` | One location with its indoor steps | |
| POST | `/locations` | Add a location | `addLocation()` |
| PUT | `/locations/{id}` | Edit a location | `updateLocation()` |
| DELETE | `/locations/{id}` | Delete a location | `deleteLocation()` |
| GET | `/path-network` | Every waypoint and walkway in one call | `getPathNetwork()` |
| POST | `/path-nodes` | Add a waypoint; returns it with its new id | `addNode()` |
| PUT | `/path-nodes/{id}` | Move or rename a waypoint | `updateNode()` |
| DELETE | `/path-nodes/{id}` | Delete a waypoint, **its walkways**, and unlink locations | `deleteNode()` |
| POST | `/path-edges` | Connect two waypoints; an existing pair is returned as-is | `addEdge()` |
| DELETE | `/path-edges/{id}` | Remove a walkway | |

Search and route-finding also run on the phone, so the apps need no endpoint for them.

## How a route is found

The admin draws one campus path network: `path_nodes` (waypoints) joined by `path_edges`
(walkways). Each location stores `linked_node_id`, the waypoint its route ends at. The User
App fetches the whole network once and works out the shortest chain of walkways itself, then
shows the location's `indoor_steps` for the part inside the building.

## Layout

| File | What it is |
|---|---|
| `app/main.py` | App, CORS and table creation on startup |
| `app/config.py` | Reads `.env` and builds the database URL |
| `app/database.py` | Async engine, session factory and the `get_db` dependency |
| `app/models.py` | The database tables |
| `app/schemas.py` | Request and response shapes |
| `app/routers/` | The endpoints: `sections.py`, `locations.py`, `path_network.py` |
| `app/seed.py` | Inserts the sample data; safe to run twice |
