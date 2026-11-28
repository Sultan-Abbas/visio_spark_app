# Navigation

How the User App guides someone from where they are to a specific room.

## The limits we design around

- **Google Maps doesn't know the campus inside.** It has no data on COMSATS Wah's floors, corridors or room numbers.
- **Google Directions doesn't know campus footpaths,** so it can't plan a walking route between campus buildings.
- **Phone GPS is only accurate to about 5–15 m outdoors.** Indoors it gets much worse, and it can't tell which floor you're on.
- **The API key doesn't find your location.** The phone's GPS does, through the `geolocator` package. The key only loads the map.

## Our approach: map outdoors, steps indoors

1. **Start point**
   - **My location:** the phone's GPS, shown as the blue dot (`myLocationEnabled: true` in `google_maps_flutter`).
   - **A fixed start** such as Main Gate. Use it when GPS is off, inaccurate or unavailable in the demo room. The brief allows this.
2. **Outdoor route on the map:** find the shortest path through the admin's waypoint network (see [data-model.md](data-model.md)) from the node nearest the start to the location's linked waypoint. Draw it as a line, show markers for the start and destination, and fit the camera to the whole route. Turn steps come from direction changes along the path and from waypoint labels ("Turn right at Library corner").
3. **Indoor steps:** below the map, list the location's `indoor_steps`, for example "Enter Block A → 2nd floor → left corridor → Room A-204."
4. **Arrival:** when the user is within about 15 m of the location pin, show "You've arrived. Follow the indoor steps below."

This meets the brief's "map or clear direction steps" requirement with both.

## If the user starts away from the network

The route line begins at the user's position, goes to the nearest waypoint, then follows the network. It is recalculated on every GPS update. If no path connects the start and the destination, the app shows "No path to this location yet" and still lists the indoor steps. More than 1.5 km from campus, it asks the user to choose a campus start point.

## Permissions

| Platform | Where | What |
|---|---|---|
| Android | `AndroidManifest.xml` | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` |
| iOS | `Info.plist` | `NSLocationWhenInUseUsageDescription` |

Ask for permission at runtime. If the user says no, fall back to the fixed start point.

## Demo checklist

- Test outdoors on campus before the demo, then also test with the fixed start point.
- Have the 3 × 2 sample locations, each with a route and indoor steps, loaded before judging.
