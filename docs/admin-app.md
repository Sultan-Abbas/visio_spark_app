# Admin App

Admins use this app to set up the sections, locations and routes that the User App shows. Code: [`admin_app/`](../admin_app).

## Features (from the brief)

1. **Manage sections:** create, rename and delete sections such as Lecture Rooms, Examination Halls, Teachers' Offices, Labs and Facilities.
2. **Manage locations:** add, edit and delete locations within a section.
3. **Manage routes:** record a route using GPS points or add waypoints by hand, and link it to a destination.

## Screens

| # | Screen | What it does |
|---|---|---|
| 1 | Sections | Lists all sections. Create or rename a section in a dialog; delete it after a confirmation. |
| 2 | Section's locations | Lists the locations in one section. Add, edit or delete them (delete asks for confirmation). Shows a message when the section is empty. |
| 3 | Location form | Name, section, building or floor, room number or description, coordinates, and indoor steps. |
| 4 | Map picker | Tap the map to set a location's coordinates. |
| 5 | Waypoint editor | Tap the map to add waypoints along campus walkways, or record GPS points while walking. Connect waypoints into paths; drag to move, long-press to delete. Every location routes over this one network. |
| 6 | Route preview | Pick any start and location and see the computed route, to check every location is connected. |

## Screen flow

```
Sections ──► Section's locations ──► Location form ──► Map picker
Sections ──► Waypoint editor ──► Route preview
```

## UX rules (from the brief)

- Ask for confirmation before deleting a section or location.
- Show a message when a section has no locations.
- Use the same colors, labels and section names as the User App.
- Text and controls must fit common phone screen sizes.

See [data-model.md](data-model.md) for the fields each screen edits.
