# Admin App

Admins use this app to set up the sections, locations and routes that the User App shows. Code: [`admin_app/`](../admin_app).

## Features (from the brief)

1. **Manage sections:** create, rename and delete sections such as Lecture Rooms, Examination Halls, Teachers' Offices, Labs and Facilities.
2. **Manage locations:** add, edit and delete locations within a section.
3. **Manage routes:** record a route using GPS points or add waypoints by hand, and link it to a destination.

## Screens

| # | Screen | What it does |
|---|---|---|
| − | Sign in | Username and password, checked by the backend. Shown first, and again when the session expires. Accounts are created on the server (`python -m app.create_admin <username> <password>`); there is no sign-up. |
| 0 | Dashboard (Home tab) | Totals, routes-recorded progress, Quick actions (+ Section, + Location, Record route) and Needs attention: locations without a working route, each with **Fix**. |
| 1 | Sections | Lists all sections. Create or rename a section in a dialog; delete it after a confirmation. |
| 2 | Section's locations | Lists the locations in one section. Add, edit or delete them (delete asks for confirmation). Shows a message when the section is empty. |
| 3 | Location form | Name, section, building or floor, room number or description, coordinates, and indoor steps. |
| 4 | Map picker | Tap the map to set a location's coordinates. |
| 5 | Routes | Lists every location and whether its route works, with the length from Main Gate. |
| 6 | Route editor | Tap the map or existing waypoints, or record GPS while walking, then save to link the route to the location. Shows the saved route as a preview. Long-press a waypoint to name, move or delete it. Every route shares one network. |

## Screen flow

```
Sections ──► Section's locations ──► Location form ──► Map picker
Routes   ──► Route editor

Bottom tabs: Home (Dashboard), Sections, Locations, Routes
```

## UX rules (from the brief)

- Ask for confirmation before deleting a section or location.
- Show a message when a section has no locations.
- Use the same colors, labels and section names as the User App.
- Text and controls must fit common phone screen sizes.

See [data-model.md](data-model.md) for the fields each screen edits.
