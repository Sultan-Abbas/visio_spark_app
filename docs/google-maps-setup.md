# Google Maps Setup

> **Not used.** Both apps use `flutter_map` with OpenStreetMap, which needs no API key. Keep this only if the team switches to Google Maps.

How to get a Google Maps API key for free and keep it safe.

## 1. Get the key

1. Open the Google Cloud Console (console.cloud.google.com) and create a project, for example `campus-navigator`.
2. Enable **Maps SDK for Android**, and **Maps SDK for iOS** if you need iOS.
3. Go to **APIs & Services → Credentials → Create credentials → API key**.

## 2. Billing: why it's still free

- Google requires a **billing account with a card** before the maps load, even if you never pay.
- Showing a map in a mobile app (Maps SDK for Android/iOS) has **no charge and no usage limit**.
- Other services such as Directions or Places have a monthly free allowance that a competition demo won't reach. We don't plan to use them.
- Pricing changes from time to time; check the Google Maps Platform pricing page before you start.

To make sure you're never charged:
- Set a **budget alert** for a small amount under **Billing → Budgets & alerts**.
- Set **daily quota caps** on every API you enable, under **APIs & Services → Quotas**.

## 3. Restrict the key

Under **Credentials → your key**:
- **Application restrictions:** Android apps. Add both package names with the debug SHA-1 fingerprint:
  - `com.visiospark.campus_navigator_admin`
  - `com.visiospark.campus_navigator_user`
  - Get the SHA-1 with `cd android && ./gradlew signingReport`.
- **API restrictions:** allow only Maps SDK for Android (and iOS if used).

## 4. Keep the key out of git

- Put the key in `android/local.properties` as `MAPS_API_KEY=...`. That file is already ignored by git.
- Pass it into `AndroidManifest.xml` through a manifest placeholder in `android/app/build.gradle.kts`.
- Never paste the key into Dart code, a README or a commit.

## 5. Flutter packages

| Package | Purpose |
|---|---|
| `google_maps_flutter` | Show the map, markers and route line |
| `geolocator` | Read the phone's GPS position |

## If you can't add a card

Use `flutter_map` with OpenStreetMap tiles instead. It needs no key and no billing, and everything in [navigation.md](navigation.md) still works.
