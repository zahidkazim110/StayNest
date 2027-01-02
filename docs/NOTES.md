# Technical notes and version history

## Location permissions

The app requests location permission only when an owner chooses **Use current GPS location**. Android fine/coarse permissions and the iOS when-in-use usage description are configured in the platform manifests.

Owners can also paste a Google Maps share link if they do not want to grant GPS permission.

## Current persistence and integration status

Owner hostel listings, room records and owner profile fields are currently stored locally with SharedPreferences. This is suitable for UI development and single-device testing; it does **not** publish a listing to other users or synchronize across devices.

The discovery screen can read owner-created listings stored on the same device. A production deployment still needs the StayNest API/database, authenticated owner-to-listing ownership, cloud image storage, live booking requests and server-side availability updates. Booking requests are shared between the student and owner roles on the same device only; they reach other phones once a backend is connected.

Google Maps links are stored with each listing and exposed on student hostel details for copying. Native in-app map rendering/navigation still requires the Google Maps platform configuration and API key.


## Current functional scope

This build remains a local-first demonstration. Listings, profiles, favourites and bookings are stored on the device. Payment choices are demonstrative only; the app does not collect or transfer real money. A production service still requires backend APIs, authentication, cloud synchronization, verified listing ownership, live booking workflows and payment-provider integration.

## What is new in 1.7.0 (real icons, one type scale, sheets, events)

- **Real icons.** The 3D picture icons are gone (`assets/icons3d` and `app_icons_3d.dart` deleted). Every icon is now a plain vector Phosphor icon through `AppIcon`: a bell for notifications, a chat bubble for messages, a heart for favourites. All icons use one size scale, `AppIconSize` (16, 20, 24, 32, 48), with 24 as the default.
- **One font, one text scale.** Plus Jakarta Sans everywhere, sizes only from `AppText` (11, 12, 14, 16, 18, 22, 26) and weights 400 to 700. `test/design_scale_test.dart` fails the build if someone writes a raw `fontSize:`, a raw icon size, a second font family or a heavier weight.
- **Sheets and popups.** `lib/components/sheets/app_sheets.dart` has `showAppSheet` (bottom sheet with a grab handle, keyboard-safe, calm animation, off under reduced motion) and `showAppConfirm` (one look for every confirm popup). Used for sort, filters, hostel actions, the booking review step, notification details, Help, Logout, Cancel booking, Decline and Delete hostel.
- **Removed filler.** The Language section that did nothing, three starter notifications that were not real events, a Help dialog that pointed to a support team that does not exist, and a wrong version number in About.
- **Events for the future backend** (`lib/core/events`): every real action fires an `AppEvent` named `object.action` (for example `hostel.saved`, `booking.requested`, `agent.asked`). Events are kept in a small on-device outbox (`EventOutbox`, at most 200) and can be sent in batches through the `EventSink` interface with `AppEvents.instance.syncTo(sink)`. No personal data is put in an event and nothing is sent anywhere yet, because there is no backend.
- Tests: `test/app_events_test.dart`, `test/design_scale_test.dart`, `test/app_icon_test.dart`; the sheets and popups are part of the layout test (320 to 800 px wide, and text at 2x) and the screenshot job.

## What is new in 1.6.0 (agentic hostel finder)

- **Hostel agent** (`lib/screens/agent`): a chat-style screen where the student describes what they need. The agent shows its work as a timeline of tool calls: `understand_request`, `search_hostels`, `relax_constraints` (only when nothing matches), `check_availability`, `rank_hostels` and `compare_hostels` (when asked). The answer is a set of ranked cards with a fit score, reasons, one honest trade-off and a link to the hostel.
- **Agent behaviour** (`lib/agent`): it asks a question when the request is too vague, loosens one requirement at a time (budget, then least important facility, room type, area, at most three times) and reports what it changed, remembers the conversation so follow-ups such as "Cheaper options", "Closest first", "Compare top 2" or "Any area" build on the last request, and never answers "cheaper" by raising the budget. The Stop button cancels a search part-way.
- **Simulated for now:** the agent runs on the phone over the four demo hostels. There is no AI service, no API key and no network call. The screens only read `AgentEvent`s from the `HostelAgent` interface, so a backend agent (FastAPI + LangGraph + PostgreSQL, calling the same tools) can replace `LocalHostelAgent` without screen changes. Keep any AI key on the server, never in the app.
- The old keyword chat (AI assistant) is removed. **AI picks** is now **Guided search**: the same budget, city, room and facility choices, turned into one sentence that is handed to the agent.
- Tests: `test/hostel_agent_test.dart` covers the parser, the tools, relaxation and every follow-up; the agent screens are part of the six-size layout test and the screenshot job.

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

