# StayNest

StayNest is a Flutter student-accommodation discovery and hostel-management app.

## Current app workflows

### Students
- Browse hostel listings in the discovery experience.
- Filter by city, monthly budget, room type and facilities.
- Open hostel details, review facilities and view owner-provided contact/location details.
- Select a room type, send a booking request and follow it in My Bookings (pending, confirmed, declined, cancelled).
- Save favourites and recently viewed hostels.

### Hostel owners
- Create a hostel listing with name, city, full address, contact number, description and facilities.
- Add a Google Maps share URL or capture the current GPS position while at the property.
- Manage rooms, room types, monthly rent per bed, total beds and available beds.
- Review property and room counts from the owner dashboard.
- Maintain owner contact details.

## Run locally

```powershell
flutter pub get
flutter analyze
flutter run
```

## Location permissions

The app requests location permission only when an owner chooses **Use current GPS location**. Android fine/coarse permissions and the iOS when-in-use usage description are configured in the platform manifests.

Owners can also paste a Google Maps share link if they do not want to grant GPS permission.

## Current persistence and integration status

Owner hostel listings, room records and owner profile fields are currently stored locally with SharedPreferences. This is suitable for UI development and single-device testing; it does **not** publish a listing to other users or synchronize across devices.

The discovery screen can read owner-created listings stored on the same device. A production deployment still needs the StayNest API/database, authenticated owner-to-listing ownership, cloud image storage, live booking requests and server-side availability updates. Booking requests are shared between the student and owner roles on the same device only; they reach other phones once a backend is connected.

Google Maps links are stored with each listing and exposed on student hostel details for copying. Native in-app map rendering/navigation still requires the Google Maps platform configuration and API key.


## Android APK release

The repository includes a GitHub Actions workflow at `.github/workflows/android-apk.yml`. It runs dependency resolution, static analysis and a release APK build when changes are pushed to `feature/play-store-polish`, when manually dispatched from the Actions tab, or when a version tag matching `v*` is pushed. Every successful build uploads the `staynest-android-apk` workflow artifact. Pushing a version tag also creates a GitHub **prerelease** and attaches `app-release.apk` to the release.

### Installable preview vs. distributable release

If no signing key is configured, Gradle uses the Android debug key to create an installable **preview APK**. This is for testing only and must not be treated as the permanent signing identity for public distribution.

For a distributable APK, create and protect a private upload/release keystore. Never commit the keystore or its passwords to this repository. Add these GitHub Actions repository secrets:

- `ANDROID_KEYSTORE_BASE64`: Base64-encoded contents of the keystore file.
- `ANDROID_KEYSTORE_PASSWORD`: Keystore password.
- `ANDROID_KEY_ALIAS`: Key alias.
- `ANDROID_KEY_PASSWORD`: Key password.

On Windows PowerShell, generate a keystore locally with `keytool`, then encode it with:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes(".\\staynest-release.jks")) | Set-Clipboard
```

Paste the result into the `ANDROID_KEYSTORE_BASE64` repository secret. Keep a secure offline backup of the keystore and passwords. Losing the signing key can prevent users from installing future updates over the existing app.

### Publish a GitHub prerelease

After the workflow is committed to your branch, create and push a version tag from the commit you want to publish:

```powershell
git checkout feature/play-store-polish
git pull origin feature/play-store-polish
git tag v1.0.1
git push origin v1.0.1
```

GitHub Actions will analyze the Flutter project, build the APK, and create a prerelease under the repository's **Releases** page. If release-signing secrets are configured, the APK uses your private release key. Without them, it is a debug-signed preview APK suitable for testing only; configure the permanent signing key before distributing an updateable public app.

### Build locally

The launcher icon is generated from `assets/app_icon/` (editable source: `assets/app_icon/source/make_icon.py`). After changing it, run `dart run flutter_launcher_icons` once so your local Android and iOS projects pick it up. CI does this automatically.

```powershell
flutter pub get
flutter analyze
flutter build apk --release
```

The APK is written to `build\\app\\outputs\\flutter-apk\\app-release.apk`.

Before public distribution, replace the template Android application ID `com.example.staynest` with a permanent package ID controlled by the app publisher. Changing it after distribution creates a different Android app identity.

### Current functional scope

This build remains a local-first demonstration. Listings, profiles, favourites and bookings are stored on the device. Payment choices are demonstrative only; the app does not collect or transfer real money. A production service still requires backend APIs, authentication, cloud synchronization, verified listing ownership, live booking workflows and payment-provider integration.

## What is new in 1.5.0 (FYP-1 frontend build)

- The 60-hostel dataset is gone. The app ships four demo hostels (`lib/models/dummy_hostels.dart`) with no phone numbers and no map links, so there is nothing to look up and nothing that can call out. Owners can still add their own listings.
- Each demo hostel has an illustrated cover and room pictures in `assets/images/hostels/`. They are drawings, not photographs; replace the files with real photos of the same name to change them.
- New look: Plus Jakarta Sans throughout, larger rounded hostel cards with picture, rating, distance and bed availability, and a parallax gallery on the hostel page.
- Motion: first-run Welcome and Tutorial scenes, cards that rise as a list opens, springy favourite hearts, press feedback on cards, a self-drawing tick on a sent booking. All motion is switched off when the phone's "remove animations" setting is on (`lib/components/motion/motion.dart`).
- No new features were added and no backend is involved.

## What is new in 1.3.0

- Hostel listings, rooms and reviews. (Version 1.5.0 replaced the bundled dataset with four demo hostels, see below.)
- Discovery rewritten: search, city, sort, budget, room type, facilities and free-bed filters; favourites on every card.
- Booking lifecycle: Pending, Confirmed, Declined, Cancelled. Owners approve or decline requests; approving takes a bed out of the listing and cancelling returns it.
- My Bookings: call the hostel, open directions, cancel a booking.
- Hostel details: Call and Open in Google Maps buttons (uses `url_launcher`), owner photos.
- Notification centre built from the student's real bookings; settings toggles now change the app.

