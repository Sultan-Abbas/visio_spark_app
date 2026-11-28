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
2. **Outdoor route on the map:** draw the admin's recorded route as a line from the start to the building entrance. Show markers for the start and the destination, and fit the camera to the whole route.
3. **Indoor steps:** below the map, list the location's `indoor_steps`, for example "Enter Block A → 2nd floor → left corridor → Room A-204."
4. **Arrival:** when the user is within about 20 m of the entrance, show "You've reached Academic Block A — follow the steps below."

This meets the brief's "map or clear direction steps" requirement with both.

## If the user starts away from a recorded route

Draw a straight dashed line from the user's position to the first point of the route, then follow the route. There's no need to call the Directions API on campus.

## Permissions

| Platform | Where | What |
|---|---|---|
| Android | `AndroidManifest.xml` | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` |
| iOS | `Info.plist` | `NSLocationWhenInUseUsageDescription` |

Ask for permission at runtime. If the user says no, fall back to the fixed start point.

## Demo checklist

- Test outdoors on campus before the demo, then also test with the fixed start point.
- Have the 3 × 2 sample locations, each with a route and indoor steps, loaded before judging.
