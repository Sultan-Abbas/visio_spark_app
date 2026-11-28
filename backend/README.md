# Backend

Shared backend for the Campus Navigator Admin and User/Visitor apps.

**Tech:** FastAPI + SQLAlchemy (async) + asyncpg, on the team's Supabase Postgres database.

> **Status:** the first version stores sections, locations and a route per location.
> It is being realigned to the waypoint network described in [../docs/backend.md](../docs/backend.md)
> (`path_nodes`, `path_edges`, `linked_node_id`), which is what the apps read.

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

| Method | Path | Purpose |
|---|---|---|
| GET | `/health` | Check the server is up |
| GET | `/sections` | List sections, ordered by `sort_order` |
| POST | `/sections` | Create a section |
| PUT | `/sections/{id}` | Rename or reorder a section |
| DELETE | `/sections/{id}` | Delete a section and its locations |
| GET | `/sections/{id}/locations` | Locations in one section |
| GET | `/locations/search?q=` | Search name, room number and teacher name |
| GET | `/locations/{id}` | One location with its indoor steps |
| POST | `/locations` | Add a location |
| PUT | `/locations/{id}` | Edit a location |
| DELETE | `/locations/{id}` | Delete a location and its route |
| GET | `/locations/{id}/route` | The route to a location |
| POST | `/locations/{id}/route` | Record a route |
| PUT | `/locations/{id}/route` | Replace a route |
| DELETE | `/locations/{id}/route` | Delete a route |

## Layout

| File | What it is |
|---|---|
| `app/main.py` | App, CORS and table creation on startup |
| `app/config.py` | Reads `.env` and builds the database URL |
| `app/database.py` | Async engine, session factory and the `get_db` dependency |
| `app/models.py` | The database tables |
| `app/schemas.py` | Request and response shapes |
| `app/routers/` | The endpoints, one file per resource |
| `app/seed.py` | Inserts the sample data; safe to run twice |
