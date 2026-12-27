# StayNest

A Flutter app that helps students find a hostel near campus, and helps owners manage their rooms.

![StayNest screens: welcome, home, hostel search and hostel details](docs/images/preview.png)

**[Download the Android APK](https://github.com/zahidkazim110/StayNest/releases)**

## For students

- Search hostels by city, monthly budget, room type and facilities
- Compare up to three hostels side by side
- Pick a room, send a booking request and follow its status
- Save favourites

## For hostel owners

- List a hostel with its facilities, photos and location
- Manage rooms, monthly rent and free beds
- Accept or decline booking requests

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install).

```bash
git clone https://github.com/zahidkazim110/StayNest.git
cd StayNest
flutter pub get
flutter run
```

## Project status

This is the frontend, with four demo hostels. Listings and bookings are saved on the phone, so they do not reach other devices yet, and no real payment is taken. A backend is the next step.

## Code

| Folder | What is in it |
|---|---|
| `lib/screens` | One folder for each screen or flow |
| `lib/components` | Shared widgets and motion |
| `lib/models` | Data models and the demo hostels |
| `test` | Tests, including one that takes screenshots |

More detail: [building and releasing](docs/RELEASING.md) and [technical notes and version history](docs/NOTES.md).
