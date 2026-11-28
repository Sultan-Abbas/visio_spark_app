# Backend Guide

For the team member building the backend. The frontend (`admin_app/`, `user_app/`) is handled separately. Work in `backend/`.

## Does the map need the backend?

**No, not to show the map.**

| Map part | Where it comes from | Backend needed? |
|---|---|---|
| Map tiles (roads, buildings) | OpenStreetMap, loaded by `flutter_map` over the internet | No |
| User's current location | The phone's GPS (`geolocator`) | No |
| Route calculation (shortest path) | Done on the phone, in the User App | No |
| Sections, locations, waypoints drawn on the map | **The backend** | **Yes** |

The backend's job is to **store the data the admin creates and give it to the User App**. Without it, a location the admin adds on one phone never reaches the user's phone, and the demo's admin-to-user flow fails.

Campus centre used by both apps: **33.744049, 72.786442** (COMSATS University Islamabad, Wah Campus).

## What to build

1. **Choose the tech:** Supabase or Firebase. Both work. Pick the one you know.
2. **Create the 4 tables or collections** below.
3. **Create, read, update and delete** for all 4.
4. **Delete rules**
   - Deleting a section also deletes its locations (the app warns the admin first).
   - Deleting a path node: also delete every edge connected to it.
5. **Access rules**
   - The Admin App can read and write.
   - The User App can only read.
   - Optional: an admin login, so only signed-in admins can write.
6. **Sample data:** at least 3 sections × 2 locations, with real COMSATS Wah coordinates, plus path nodes and edges that connect all 6 locations.
7. **Connection details:** share the project URL and the key that's safe for apps with the frontend team directly. **Never commit keys or `.env` files.**
8. **Optional live updates,** so the User App sees admin changes without refreshing.

## Data

Field names must match exactly; the frontend reads them by these names. Change them only after agreeing with the frontend team.

### `sections`

| Field | Type | Notes |
|---|---|---|
| `id` | id | |
| `name` | text, required, unique | e.g. Lecture Rooms |
| `color` | text | Hex, e.g. `#1E88E5`; used for map pins |
| `icon` | text | Icon name, e.g. `school` |
| `sort_order` | integer | Display order |

### `locations`

| Field | Type | Notes |
|---|---|---|
| `id` | id | |
| `section_id` | links to `sections.id`, required | |
| `name` | text, required | e.g. Lecture Room 204 |
| `building` | text | e.g. Academic Block A |
| `floor` | text | e.g. Ground floor |
| `room_number` | text, optional | e.g. A-204 |
| `teacher_name` | text, optional | For teachers' offices; searchable |
| `description` | text, optional | |
| `lat`, `lng` | decimal, required | The location's map position |
| `indoor_steps` | list of text | e.g. "Enter Block A", "Second door on the left" |
| `linked_node_id` | links to `path_nodes.id`, optional | Waypoint where this location's route ends; set to null if that waypoint is deleted |

### `path_nodes` (waypoints)

| Field | Type | Notes |
|---|---|---|
| `id` | id | |
| `lat`, `lng` | decimal, required | |
| `label` | text, optional | e.g. Main Gate, Library corner; used in direction steps |

### `path_edges` (walkways between waypoints)

| Field | Type | Notes |
|---|---|---|
| `id` | id | |
| `from_node_id` | links to `path_nodes.id`, required | |
| `to_node_id` | links to `path_nodes.id`, required | |

Edges work in both directions. Don't store the same pair twice.

## What the apps will call

The frontend uses one Dart data interface. The backend person fills in a version of it that talks to the real backend.

| Method | Used by |
|---|---|
| `getSections()` | Both |
| `addSection()`, `renameSection()`, `deleteSection()` | Admin |
| `getLocations({sectionId})` | Both |
| `addLocation()`, `updateLocation()`, `deleteLocation()` | Admin |
| `getPathNetwork()`: all nodes and edges in one call | Both |
| `addNode()` (returns the new id), `updateNode()`, `deleteNode()`, `addEdge()` | Admin |

Search and route calculation happen on the phone, so the backend needs no endpoint for them.

## Order of work (3-hour competition)

| Time | Task |
|---|---|
| 0:00–0:20 | Set up the project and create the 4 tables |
| 0:20–1:00 | Access rules, delete rules, sample data |
| 1:00–1:30 | Share the connection details with the frontend team |
| 1:30–2:30 | Write the backend version of the data interface |
| 2:30–3:00 | Connect both apps and test the full flow with the frontend team |
