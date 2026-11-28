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
| 5 | Route editor | Record GPS points while walking, or tap waypoints on the map. The route is saved against a destination location. |
| 6 | Route preview | Shows the saved route on the map so the admin can check it before the user sees it. |

## Screen flow

```
Sections ──► Section's locations ──► Location form ──► Map picker
                                          │
                                          └──► Route editor ──► Route preview
```

## UX rules (from the brief)

- Ask for confirmation before deleting a section or location.
- Show a message when a section has no locations.
- Use the same colors, labels and section names as the User App.
- Text and controls must fit common phone screen sizes.

See [data-model.md](data-model.md) for the fields each screen edits.
