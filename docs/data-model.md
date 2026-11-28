# Data Model

The data both apps share. The Admin App writes it and the User App reads it. The backend that stores it is not chosen yet.

## Section

| Field | Type | Example |
|---|---|---|
| `id` | id | |
| `name` | text, unique | Lecture Rooms |
| `sort_order` | number | 1 |

## Location

| Field | Type | Example |
|---|---|---|
| `id` | id | |
| `section_id` | links to Section | Lecture Rooms |
| `name` | text | Lecture Room 204 |
| `building` | text | Academic Block A |
| `floor` | text | 2nd floor |
| `room_number` | text, optional | A-204 |
| `teacher_name` | text, optional (offices) | Dr. … |
| `description` | text, optional | Next to the CS department office |
| `latitude`, `longitude` | decimal numbers | Building entrance coordinates |
| `indoor_steps` | list of text | "Enter Block A", "Take the stairs to the 2nd floor", "Turn left; Room A-204 is the third door" |

## Route

| Field | Type | Example |
|---|---|---|
| `id` | id | |
| `location_id` | links to Location | Lecture Room 204 |
| `start_name` | text | Main Gate |
| `points` | ordered list of `{lat, lng}` | Recorded GPS points or hand-placed waypoints |
| `source` | `gps` or `manual` | gps |

## Sample data (the brief needs at least 3 sections × 2 locations)

| Section | Locations |
|---|---|
| Lecture Rooms | 2 rooms |
| Labs | 2 labs |
| Teachers' Offices | 2 offices |

Use real COMSATS Wah coordinates: long-press a spot in Google Maps to copy them.
