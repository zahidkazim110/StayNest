# StayNest

A Flutter app that helps students find a hostel near campus, and helps owners manage their rooms.

![StayNest screens: welcome, home, hostel search and hostel details](docs/images/preview.png)

**[Download the Android APK](https://github.com/zahidkazim110/StayNest/releases)**

## For students

- Ask the hostel agent in your own words, for example "single room with Wi-Fi under 25000 near H-13". It shows each step it takes (read, search, check beds, rank) and explains every pick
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

## Hostel agent

The agent works in steps, the way a person would: it reads the request, searches the listings, checks free beds, ranks the matches and explains them. If nothing fits, it loosens one requirement at a time and says what it changed. It asks a question when the request is too vague, and it remembers the conversation, so "cheaper options" or "closest first" build on the last answer.

In this version the agent runs on the phone over the four demo hostels, with no AI service and no internet. It sits behind a small `HostelAgent` interface, so a backend agent (an LLM that calls the same search, availability and ranking tools on a server) can replace it without changing any screen.

## Look and feel

One font (Plus Jakarta Sans) and one size scale for text (`AppText`) and icons (`AppIconSize`), so every screen looks the same. Icons are plain vector icons, the way real apps draw them. Pop-ups and pull-up sheets come from `lib/components/sheets`. Every real action (sign-up, saving a hostel, a booking, an agent question) also fires a named event (`lib/core/events`), so a backend can later collect them. Nothing leaves the phone yet.

## Project status

This is the frontend, with four demo hostels. Listings and bookings are saved on the phone, so they do not reach other devices yet, and no real payment is taken. A backend with a live AI agent is the next step.

## Code

| Folder | What is in it |
|---|---|
| `lib/screens` | One folder for each screen or flow |
| `lib/agent` | The hostel agent: request parser, search and ranking tools, step events |
| `lib/components` | Shared widgets, sheets and motion |
| `lib/core/events` | Named app events and the on-device outbox for a future backend |
| `lib/models` | Data models and the demo hostels |
| `test` | Tests, including one that takes screenshots |

More detail: [building and releasing](docs/RELEASING.md) and [technical notes and version history](docs/NOTES.md).
