# User/Visitor App

Students and visitors use this app to find a room, office, lab or facility on campus. Code: [`user_app/`](../user_app).

## Features (from the brief)

1. **Browse by section:** show the sections the admin created; opening one lists its locations.
2. **Search:** find a room, teacher or facility by name.
3. **View details:** name, section, building or floor and the other saved details.
4. **Navigate:** start from your current location or a provided starting point, and see the route on a map with direction steps.

## Screens

| # | Screen | What it does |
|---|---|---|
| 1 | Home | Section cards and a search bar. |
| 2 | Section's locations | Locations in the chosen section, or a message if it has none. |
| 3 | Search results | Shown on Home while typing: matches by name, room, teacher, building or section, or a message if nothing matches. |
| 4 | Location details | Name, section, building or floor, room number, description, and a **Start navigation** button. |
| 5 | Navigation | Map with the user's position, the route line to the destination, and the direction steps. The start can be **My location** or a fixed point such as **Main Gate**. |

Camera guidance with arrows is optional in the brief; we'll add it only if there's time left.

## Screen flow

```
Home ──► Section's locations ──► Location details ──► Navigation
  │                                   ▲
  └──► Search results ────────────────┘
```

See [navigation.md](navigation.md) for how the route and steps work.
