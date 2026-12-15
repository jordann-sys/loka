# LOKA — Real-Time Social Location Sharing & Personal Safety

**Tagline:** *Stay Connected. Stay Safe.*

## UI/UX Showcase Build (Backend-Ready Architecture)

This build delivers the complete interactive **LOKA UI/UX** using Riverpod state controllers and clean domain models so your backend teammate can swap in **Firebase Auth, Cloud Firestore, Google Maps Flutter, Geolocator, and FCM** without rewriting screens.

### Implemented Flows
- **Authentication:** Login, Register, Forgot Password, input validation, and 1-tap **Preview Demo UI** sign-in.
- **Home / Interactive Map:** Pan/zoom stylized map canvas, live/stale friend avatar pins with battery & accuracy metrics, Ghost Mode & Pause Sharing controls, circle filters, Friend Location Details bottom sheet, **Saved Places & Geofencing** (`/home/places`), and consent-gated **Location History** (`/home/history`).
- **Friends & Circles:** Live search/filter, per-friend location sharing toggle, friend removal/blocking, incoming Requests (Accept/Decline), and Private Circles creation.
- **Chat:** `All / Direct / Circles` filters, unread badges, new conversation sheet, and full **Chat Room** (`/chat/:id`) with timestamps, read receipts, and area-pin tags.
- **Safety & SOS:** Press-and-hold (2s) or 3s countdown SOS activation, live delivery status (`Queued` -> `Sent` -> `Delivered`), dedicated **Emergency Tracking View** (`/safety/tracking/:eventId`), **"I'm Safe"** confirmation resolution, SOS event history, emergency contacts CRUD, and manual `112` dialer action.
- **Profile:** Editable display name, copyable unique LOKA ID, Privacy/Ghost/History consent switches, and shortcuts to Places & Timeline.

### Teammate Backend Handoff Points
- **Auth:** Swap `LocalAuthRepository` in `lib/features/authentication/presentation/auth_controller.dart` with a `FirebaseAuthRepository` implementing `AuthRepository`.
- **Friends / Circles / Map:** Connect `friendsControllerProvider` and `placesHistoryControllerProvider` to Cloud Firestore streams + `google_maps_flutter` + `geolocator`.
- **Chat:** Connect `chatControllerProvider` to `conversations` & `messages` Firestore collections + FCM push triggers.
- **SOS:** Connect `safetyControllerProvider` to idempotent Cloud Functions creating `sos_events` and dispatching FCM alerts.

### Running & Verifying
```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```
