# Data Model

The data both apps share. The Admin App writes it and the User App reads it. The exact backend fields are in [backend.md](backend.md); keep the two in sync.

## The four parts

| Part | What it is | Example |
|---|---|---|
| **Section** | A group of locations | Lecture Rooms, Labs, Teachers' Offices |
| **Location** | A place users search for and navigate to | Lecture Room A-204 |
| **Path node** (waypoint) | A point on a campus walkway, placed by the admin | Main Gate, Library corner |
| **Path edge** (walkway) | A connection between two path nodes | Main Gate ↔ Library corner |

The path nodes and edges form one **campus path network**. The admin draws it once, and every location uses it.

## How a route is made

1. Find the path node nearest the start (the user's GPS position, or Main Gate).
2. Find the path node nearest the destination location.
3. The User App computes the shortest chain of edges between them, on the phone.
4. It draws start → nodes → destination, then shows the location's `indoor_steps`.

No route is stored per location, so a new location needs only a pin. It routes automatically.

Each location also keeps `linked_node_id`: the waypoint where its route ends. The User App routes from the start to that waypoint, then to the location pin.

## Location fields

`name`, `section`, `building`, `floor`, `room_number`, `teacher_name`, `description`, `lat`/`lng`, `indoor_steps`. Full types are in [backend.md](backend.md).

## Sample data (the brief needs at least 3 sections × 2 locations)

| Section | Locations |
|---|---|
| Lecture Rooms | 2 rooms |
| Labs | 2 labs |
| Teachers' Offices | 2 offices |

Plus path nodes along the campus roads that connect all 6 locations and Main Gate. Campus centre: **33.744049, 72.786442**.
