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
| 0 | Bottom bar | **Home**, **Search** and **Saved** tabs. Detail pages open full screen above it. |
| 1 | Home | Headline, search bar, a grid of colour section tiles and the places opened recently. |
| 2 | Section's locations | Locations in the chosen section, or a message if it has none. |
| 3 | Search (tab), and results on Home while typing: matches by name, room, teacher, building or section, or a message if nothing matches. |
| 4 | Location details | Name, section, building or floor, room number, description, and a **Start navigation** button. |
| 4b | Saved (tab) | Places bookmarked from a details page, kept on the device. |
| 5 | Navigation | Full-screen map with the route line, a floating card with the next turn, and a draggable card with the destination, start-point chips (**My location** or **Main Gate**) and every direction step. |

## Error screens

| Screen | When |
|---|---|
| Can't reach campus data | Data failed to load; **Try again** reloads it |
| Page not found | An unknown link or address |
| No longer available | The section or location was deleted |

The Admin App uses the same screens.

Camera guidance with arrows is optional in the brief; we'll add it only if there's time left.

## Screen flow

```
Home ──► Section's locations ──► Location details ──► Navigation
  │                                   ▲
  └──► Search results ────────────────┘
```

See [navigation.md](navigation.md) for how the route and steps work.
