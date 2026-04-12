# VeloBodia — Architecture Documentation

> Bike-sharing Flutter app. Dart SDK ^3.10.4. State management via **Provider + ChangeNotifier**. Data via **Firebase Realtime Database REST API**.

---

## Table of Contents

1. [Directory Structure](#1-directory-structure)
2. [Dependency Injection Map](#2-dependency-injection-map)
3. [Global State](#3-global-state)
4. [Data Layer](#4-data-layer)
5. [Domain Models](#5-domain-models)
6. [Feature: App Launch & Subscription Hydration](#6-feature-app-launch--subscription-hydration)
7. [Feature: Station Map & Search](#7-feature-station-map--search)
8. [Feature: Station Detail & Slot Selection](#8-feature-station-detail--slot-selection)
9. [Feature: Booking & Ride Start](#9-feature-booking--ride-start)
10. [Feature: Active Ride & Completion](#10-feature-active-ride--completion)
11. [Feature: Subscription Management & Purchase](#11-feature-subscription-management--purchase)
12. [Navigation Reference](#12-navigation-reference)
13. [Theme & Styling](#13-theme--styling)

---

## 1. Directory Structure

```text
lib/
├── main_dev.dart                          # Dev-flavor entry: builds devProviders list
├── main_common.dart                       # App root: MyApp, MultiProvider, bottom nav
│
├── data/
│   ├── config/
│   │   └── firebase_config.dart           # Base URI + path constants for Firebase REST
│   ├── dtos/
│   │   ├── bike_dto.dart                  # BikeDto.fromJson / toJson
│   │   ├── station_dto.dart               # StationDto.fromJson / toJson
│   │   └── subscription_dto.dart          # SubscriptionDto.fromJson / toJson
│   └── repositories/
│       ├── bike/
│       │   ├── bike_repository.dart        # Abstract interface
│       │   ├── bike_repository_firebase.dart
│       │   └── bike_repository_mock.dart
│       ├── station/
│       │   ├── station_repository.dart     # Abstract interface
│       │   ├── station_repository_firebase.dart
│       │   └── station_repository_mock.dart
│       └── subscription/
│           ├── subscription_repository.dart # Abstract interface
│           ├── subscription_repository_firebase.dart
│           └── subscription_repository_mock.dart
│
├── model/
│   ├── bike/bike.dart
│   ├── bike_slot/bike_slot.dart
│   ├── station/station.dart
│   └── subscription/subscription.dart
│
└── ui/
    ├── screens/
    │   ├── booking/
    │   │   ├── booking_screen.dart
    │   │   ├── view_model/booking_view_model.dart
    │   │   └── widgets/
    │   │       ├── booking_content.dart
    │   │       └── booking_detail_tile.dart
    │   ├── payment/
    │   │   └── payment_screen.dart
    │   ├── ride/
    │   │   ├── ride_screen.dart
    │   │   ├── view_model/ride_view_model.dart
    │   │   └── widgets/ride_content.dart
    │   ├── station_detail/
    │   │   ├── station_detail_screen.dart
    │   │   ├── view_model/station_detail_view_model.dart
    │   │   └── widgets/
    │   │       ├── station_detail_content.dart
    │   │       └── station_detail_tile.dart
    │   └── subscription/
    │       ├── subscription_screen.dart
    │       ├── view_model/subscription_view_model.dart
    │       └── widgets/
    │           ├── subscription_content.dart
    │           └── subscription_tile.dart
    ├── states/
    │   ├── ride_state.dart                 # Global: active ride tracking
    │   ├── settings_state.dart             # Global: accent color preference
    │   └── subscription_state.dart         # Global: active subscription
    ├── theme/
    │   └── theme.dart
    ├── utils/
    │   ├── animation_utils.dart            # SwipeToRideControl widget
    │   └── async_value.dart               # (unused)
    └── widgets/
        ├── active_ride_banner.dart
        ├── app_dialog.dart                # (empty/unused)
        ├── current_location_button.dart
        ├── ride_completed_overlay.dart
        ├── ride_map_widget.dart
        ├── ride_station_markers_widget.dart
        └── ride_unlocked_overlay.dart
```

---

## 2. Dependency Injection Map

All injection uses Flutter's **Provider** package. There is a single injection root in `main_common.dart` that receives a provider list built by the flavor entry file.

### Injection Root — `main_common.dart`

```dart
runApp(
  MultiProvider(
    providers: devProviders,   // built in main_dev.dart
    child: MyApp(),
  ),
)
```

### App-level Providers — `main_dev.dart`

| Provider Type | Type Token | Concrete Implementation |
| --- | --- | --- |
| `Provider<BikeRepository>` | `BikeRepository` | `BikeRepositoryFirebase` |
| `Provider<StationRepository>` | `StationRepository` | `StationRepositoryFirebase` |
| `Provider<SubscriptionRepository>` | `SubscriptionRepository` | `SubscriptionRepositoryFirebase` |
| `ChangeNotifierProvider<AppSettingsState>` | `AppSettingsState` | `AppSettingsState()` |
| `ChangeNotifierProvider<SubscriptionState>` | `SubscriptionState` | `SubscriptionState(repo)` |
| `ChangeNotifierProvider<RideState>` | `RideState` | `RideState()` |

`SubscriptionState` depends on `SubscriptionRepository`, so its provider must appear after the repository in the list. It reads the repo via `context.read<SubscriptionRepository>()` inside the `create` callback.

### Screen-level Providers

Each screen wraps its content widget in a scoped `ChangeNotifierProvider` that owns the ViewModel. The ViewModel constructor receives dependencies via `context.read<T>()` at creation time. When the screen is popped, the ViewModel is disposed.

| Screen | ViewModel | Dependencies pulled at creation |
| --- | --- | --- |
| `RideScreen` | `RideViewModel` | `StationRepository` |
| `StationDetailScreen` | `StationDetailViewModel` | `StationRepository`, `BikeRepository`, `stationId` (constructor arg) |
| `BookingScreen` | `BookingViewModel` | `StationRepository`, `BikeRepository`, `SubscriptionState`, `stationId`, `slotId` |
| `SubscriptionScreen` | `SubscriptionViewModel` | `SubscriptionRepository`, `SubscriptionState` |

```dart
// Pattern used in every screen
ChangeNotifierProvider(
  create: (context) => RideViewModel(
    stationRepository: context.read<StationRepository>(),
  ),
  child: const RideContent(),
)
```

Content widgets consume the ViewModel:

```dart
context.watch<RideViewModel>()  // subscribes — rebuilds on notifyListeners()
context.read<RideViewModel>()   // one-shot read inside callbacks — no rebuild
```

---

## 3. Global State

Three `ChangeNotifier` classes are registered at the app root and are accessible from any widget in the tree via `context.watch` / `context.read`.

### `RideState` — [lib/ui/states/ride_state.dart](lib/ui/states/ride_state.dart)

Tracks the single in-progress ride. Purely in-memory — nothing is persisted to Firebase.

```
ActiveRide
  ├── bike: Bike
  ├── subscription: Subscription
  ├── startTime: DateTime
  ├── elapsed   → Duration  (DateTime.now() - startTime)
  └── remaining → Duration  (subscription.rideDuration - elapsed)

RideState (ChangeNotifier)
  ├── _ride: ActiveRide?
  ├── _rideJustCompleted: bool
  ├── isActive            → _ride != null
  ├── rideJustCompleted   → _rideJustCompleted
  ├── startRide(ActiveRide)  → sets _ride, notifies
  ├── endRide()              → nulls _ride, sets _rideJustCompleted=true, notifies
  └── clearCompletion()      → sets _rideJustCompleted=false, notifies
```

**Consumers:**

| Widget | How it uses RideState |
| --- | --- |
| `RideContent` | `watch` — shows/hides overlays and banner padding |
| `ActiveRideBanner` | `watch` — drives countdown display and complete button |
| `StationDetailContent` | `read` — guards "Ride" button (disabled if ride active) |
| `BookingContent` | `read` — calls `startRide()` on swipe completion |

### `SubscriptionState` — [lib/ui/states/subscription_state.dart](lib/ui/states/subscription_state.dart)

Tracks the currently active subscription. Delegates persistence to `SubscriptionRepository`.

```
SubscriptionState (ChangeNotifier)
  ├── _active: Subscription?
  ├── active           → Subscription?
  ├── hasActive        → bool
  ├── isActiveId(id)   → bool
  ├── setActive(Subscription)            → saves ID to repo + notifies
  ├── loadActive(List<Subscription>)     → reads persisted ID, hydrates _active
  └── clear()                            → deletes from repo + notifies
```

**Consumers:**

| Widget | How it uses SubscriptionState |
| --- | --- |
| `StationDetailContent` | `read` — chooses "Get Pass" vs "Ride" button |
| `BookingViewModel` | `read` at construction — snapshot of `active` for ride creation |
| `SubscriptionViewModel` | `read` — calls `loadActive()` on init and `clear()` on cancel |
| `SubscriptionContent` | `watch` — shows "Current Active Plan" badge and cancel button |
| `PaymentScreen` | `read` — calls `setActive()` after simulated payment |

### `AppSettingsState` — [lib/ui/states/settings_state.dart](lib/ui/states/settings_state.dart)

Thin settings store. Currently only tracks accent color.

```
AppSettingsState (ChangeNotifier)
  ├── _accentColor: Color  (default #FF5948)
  └── updateAccentColor(Color) → notifies
```

---

## 4. Data Layer

### Firebase Configuration — [lib/data/config/firebase_config.dart](lib/data/config/firebase_config.dart)

All network calls are plain HTTP REST to Firebase Realtime Database. No Firebase SDK is used.

```
Base URI: https://velobodia-default-rtdb.asia-southeast1.firebasedatabase.app

GET  /bikes.json
GET  /bikeSlots.json
GET  /stations.json
GET  /subscriptions.json
GET  /users/demo_user/activeSubscriptionId.json
PUT  /users/demo_user/activeSubscriptionId.json   ← scalar string, so PUT not PATCH
DEL  /users/demo_user/activeSubscriptionId.json
```

### Repository Interfaces

Each repository is an abstract class. The concrete implementation (Firebase or Mock) is decided entirely at the injection root — no screen or ViewModel ever references a concrete class.

```dart
abstract class BikeRepository {
  Future<List<Bike>>     fetchBikes();
  Future<Bike?>          fetchBikeById(String id);
  Future<List<BikeSlot>> fetchBikeSlots();
  Future<BikeSlot?>      fetchBikeSlotById(String id);
}

abstract class StationRepository {
  Future<List<Station>> fetchStations();
  Future<Station?>      fetchStationById(String id);
}

abstract class SubscriptionRepository {
  Future<String?>            fetchActiveSubscriptionId();
  Future<void>               saveActiveSubscriptionId(String id);
  Future<void>               clearActiveSubscriptionId();
  Future<List<Subscription>> fetchSubscriptions();
}
```

`StationRepositoryFirebase` fetches `/stations.json` and `/bikeSlots.json` separately, then joins them by ID prefix to populate each station's `slots` list.

### DTOs

DTOs translate between raw Firebase JSON maps and typed domain models.

| DTO | Domain Model | Notes |
| --- | --- | --- |
| `BikeDto` | `Bike` | Flat: id, name, imageUrl |
| `BikeSlotDto` | `BikeSlot` | Optionally nests a `BikeDto` |
| `StationDto` | `Station` | Receives joined `BikeSlot` list from repo |
| `SubscriptionDto` | `Subscription` | `duration` serialised as integer seconds |

### Mock Implementations

`*Mock` variants replace Firebase with hardcoded data + a 3-second `Future.delayed` to simulate latency. `StationRepositoryMock` has 21 Phnom Penh stations. Swapping to mock requires only changing the `create:` callbacks in `main_dev.dart`.

---

## 5. Domain Models

```dart
// lib/model/bike/bike.dart
class Bike {
  final String id;
  final String name;
  final String imageUrl;
}

// lib/model/bike_slot/bike_slot.dart
class BikeSlot {
  final String  id;
  final String  slotNumber;
  final bool    isAvailable;
  final Bike?   bike;       // nested model (null if slot is empty)
  final String? bikeId;     // flat redundant fields kept for Firebase shape
  final String? bikeName;
  final String? bikeImage;
}

// lib/model/station/station.dart
class Station {
  final String         id;
  final String         name;
  final double         latitude;
  final double         longitude;
  final int            totalSlots;
  final int            availableSlots;
  final List<BikeSlot> slots;
  final BikeSlot?      bikeslot;  // unused — kept for schema compat
}

// lib/model/subscription/subscription.dart
class Subscription {
  final String   id;
  final String   label;         // e.g. "Day Pass"
  final String   description;
  final double   price;
  final Duration duration;      // validity window of the pass
  final Duration rideDuration;  // maximum time per individual ride
}
```

---

## 6. Feature: App Launch & Subscription Hydration

### 6.1 Frontend — Screens & Flow

**Screen:** `MyApp` (root widget in [lib/main_common.dart](lib/main_common.dart))  
**State involved:** `SubscriptionState` (global)

When `MyApp` mounts, it immediately rehydrates the active subscription from persistent storage so that all downstream screens (StationDetail, Booking) can read `SubscriptionState.hasActive` correctly before the user interacts with anything.

```
MyApp.initState()
  1. context.read<SubscriptionRepository>().fetchSubscriptions()
       → returns List<Subscription>
  2. context.read<SubscriptionState>().loadActive(subscriptions)
       → internally calls repo.fetchActiveSubscriptionId()
       → finds matching Subscription in the list by ID
       → sets _active
       → calls notifyListeners()
```

The app then renders the bottom navigation with two tabs:

- **Tab 0** — `RideScreen`
- **Tab 1** — `SubscriptionScreen`

---

### 6.2 Backend — Models, Repos, Services

| Involved | Role |
| --- | --- |
| `SubscriptionRepository` | Fetches all plans + reads persisted active ID |
| `SubscriptionState` | Holds hydrated `Subscription?` for the session |
| `Subscription` model | Domain object stored in `SubscriptionState._active` |
| `SubscriptionDto` | Translates Firebase JSON → `Subscription` |

---

### 6.3 Database

Two Firebase reads happen at launch:

```
GET /subscriptions.json
  → returns { "sub_day": {...}, "sub_monthly": {...}, "sub_annual": {...} }

GET /users/demo_user/activeSubscriptionId.json
  → returns "sub_monthly"   (or null if none saved)
```

The subscription list is fetched first because `loadActive` needs it to convert the raw stored ID string into a full `Subscription` object.

---

### 6.4 Frontend — Notifications & Updates

`loadActive()` calls `notifyListeners()` after it sets `_active`. However at this point no screen has rendered yet, so no widget rebuilds are triggered during launch. The value is simply available in `SubscriptionState` by the time any screen's `build()` runs.

**Error handling:** If either Firebase call throws, the exception is caught inside `MyApp._loadPersistedSubscription()`. `SubscriptionState._active` remains `null`, and the app continues. The user will see "Get Pass" instead of "Ride" in StationDetail, which is the safe fallback.

---

## 7. Feature: Station Map & Search

### 7.1 Frontend — Screens & Flow

**Screen:** `RideScreen` → `RideContent`  
**Files:** [lib/ui/screens/ride/ride_screen.dart](lib/ui/screens/ride/ride_screen.dart), [lib/ui/screens/ride/view_model/ride_view_model.dart](lib/ui/screens/ride/view_model/ride_view_model.dart), [lib/ui/screens/ride/widgets/ride_content.dart](lib/ui/screens/ride/widgets/ride_content.dart)  
**State involved:** `RideViewModel` (scoped), `RideState` (global)

`RideScreen` creates a scoped `ChangeNotifierProvider<RideViewModel>` and renders `RideContent` as its child.

**User flow:**

```
RideScreen mounts
  → RideViewModel._init() called in constructor
  → status = RideStatus.loading, notifyListeners()
  → await stationRepository.fetchStations()
  → stations = result, status = RideStatus.success, notifyListeners()
  → RideContent rebuilds: map renders with station pins

User types in search field
  → RideViewModel.updateSearchQuery(text)
  → filteredStations recomputed (name/id case-insensitive match)
  → notifyListeners()
  → RideContent rebuilds: dropdown shows matching stations

User taps a station in dropdown
  → RideViewModel.focusOnStation(station)
  → _focusTarget = station.latlng, _focusTick++
  → notifyListeners()
  → RideContent rebuilds: MapController.move() animates to station

User taps a station pin on map
  → RideStationMarkersWidget calls onStationSelected(station)
  → RideViewModel.selectStationFromMap(station)
  → Navigator.push(StationDetailScreen(stationId: station.id))
```

**RideViewModel state shape:**

```
enum RideStatus { loading, success, error }

RideViewModel
  ├── stations: List<Station>
  ├── _searchQuery: String
  ├── _focusTarget: LatLng?
  ├── _focusTick: int           (incremented each focus — triggers map move)
  ├── status: RideStatus
  ├── errorMessage: String?
  ├── filteredStations          → computed from stations + _searchQuery
  └── phnomPenhCenter           → LatLng(11.5564, 104.9282)
```

---

### 7.2 Backend — Models, Repos, Services

| Involved | Role |
| --- | --- |
| `StationRepository` | Fetches all stations including their slots |
| `Station` model | Carries name, coordinates, availableSlots count |
| `BikeSlot` model | Embedded in Station.slots (used for pin colour) |
| `StationDto` | Parses Firebase JSON + joins BikeSlot data |

`StationRepositoryFirebase.fetchStations()` makes two HTTP calls internally:

```
GET /stations.json   → raw station objects
GET /bikeSlots.json  → all slots across all stations
```

It then joins them: a slot with id `"STN01_slot_1"` belongs to the station with id `"STN01"`. The result is a `List<Station>` where each station has its `slots` populated.

---

### 7.3 Database

```
GET /stations.json
  → {
      "STN01": { "name": "Central Market", "lat": ..., "lng": ..., "totalSlots": 10, ... },
      ...
    }

GET /bikeSlots.json
  → {
      "STN01_slot_1": { "slotNumber": "1", "isAvailable": true, "bikeId": "BK01", ... },
      ...
    }
```

No write operations occur in this feature.

---

### 7.4 Frontend — Notifications & Updates

`RideContent` calls `context.watch<RideViewModel>()` at the top of `build()`. Any `notifyListeners()` from the ViewModel causes the entire `RideContent` to rebuild.

**Rebuild triggers:**

| Trigger | State change | Visual effect |
| --- | --- | --- |
| `_init()` starts | `status = loading` | Loading spinner shown |
| `_init()` succeeds | `status = success, stations = [...]` | Map pins rendered |
| `updateSearchQuery()` | `_searchQuery` changed | Dropdown list filtered |
| `focusOnStation()` | `_focusTarget`, `_focusTick` changed | Map animates to station |

`RideContent` also calls `context.watch<RideState>()` to reactively adjust the map's bottom padding and show/hide the `ActiveRideBanner` whenever an active ride starts or ends (driven by a separate feature — see §10).

**Error handling:** If `fetchStations()` throws, `_init()` catches it, sets `status = error` and `errorMessage`, then calls `notifyListeners()`. `RideContent` renders an error message and a "Retry" button that calls `RideViewModel.retry()`, which re-runs `_init()`.

---

## 8. Feature: Station Detail & Slot Selection

### 8.1 Frontend — Screens & Flow

**Screen:** `StationDetailScreen` → `StationDetailContent`  
**Files:** [lib/ui/screens/station_detail/station_detail_screen.dart](lib/ui/screens/station_detail/station_detail_screen.dart), [lib/ui/screens/station_detail/view_model/station_detail_view_model.dart](lib/ui/screens/station_detail/view_model/station_detail_view_model.dart), [lib/ui/screens/station_detail/widgets/station_detail_content.dart](lib/ui/screens/station_detail/widgets/station_detail_content.dart)  
**State involved:** `StationDetailViewModel` (scoped), `SubscriptionState` (global, read-only here)

`StationDetailScreen` receives `stationId` as a constructor argument and passes it into its ViewModel.

**User flow:**

```
Screen mounts
  → StationDetailViewModel._init() called in constructor
  → status = loading, notifyListeners()
  → await stationRepository.fetchStationById(stationId)
  → station = result, status = success, notifyListeners()
  → StationDetailContent rebuilds: station name, coordinates, slot list shown

User taps a BikeSlot tile
  → StationDetailViewModel.selectSlot(slotId)
  → selectedSlotId = slotId, notifyListeners()  (bottom panel slides in immediately)
  → await bikeRepository.fetchBikeById(slot.bikeId)
  → bikeDetailsCache[slotId] = bike, notifyListeners()  (bike info populates panel)

Bottom panel appears — two possible buttons:
  → SubscriptionState.hasActive == true  → shows "Ride" button
  → SubscriptionState.hasActive == false → shows "Get Pass" button

User taps "Ride"
  → Navigator.push(BookingScreen(stationId: station.id, slotId: selectedSlot.id))
  → awaits result (bool?)
  → if result == true → Navigator.pop()  (chain-pop back to map)

User taps "Get Pass"
  → Navigator.pushNamed('/subscription')
```

**StationDetailViewModel state shape:**

```
StationDetailViewModel
  ├── station: Station?
  ├── selectedSlotId: String?
  ├── bikeDetailsCache: Map<String, Bike?>
  ├── status: StationStatus
  ├── slots             → station.slots filtered to isAvailable == true
  └── selectedSlot      → slots.firstWhere(id == selectedSlotId)
```

---

### 8.2 Backend — Models, Repos, Services

| Involved | Role |
| --- | --- |
| `StationRepository` | Fetches station + its slots by ID |
| `BikeRepository` | Fetches bike details for the selected slot |
| `Station` model | Full station data including slot list |
| `BikeSlot` model | Individual slot with availability flag |
| `Bike` model | Bike details (name, image) shown in bottom panel |
| `StationDto` | Parses Firebase JSON including joined slot data |
| `BikeDto` | Parses Firebase JSON for bike details |

`bikeDetailsCache` avoids re-fetching the same bike when the user taps back to a previously selected slot.

---

### 8.3 Database

```
GET /stations/STN01.json    (fetchStationById uses a filtered query)
  → { "name": "...", "lat": ..., ... }

GET /bikeSlots.json         (StationRepositoryFirebase always fetches all slots and filters)
  → { "STN01_slot_1": { ... }, "STN01_slot_2": { ... }, ... }

GET /bikes/BK01.json        (fetchBikeById — triggered when user selects a slot)
  → { "name": "VeloBike 01", "imageUrl": "..." }
```

No write operations occur in this feature.

---

### 8.4 Frontend — Notifications & Updates

`StationDetailContent` calls `context.watch<StationDetailViewModel>()`. Each `notifyListeners()` call rebuilds the whole content widget.

**Rebuild triggers:**

| Trigger | State change | Visual effect |
| --- | --- | --- |
| `_init()` starts | `status = loading` | Loading spinner |
| `_init()` succeeds | `status = success, station = ...` | Slot list rendered |
| `selectSlot()` called | `selectedSlotId` set | Bottom panel slides in |
| Bike fetch completes | `bikeDetailsCache` updated | Bike name/image populated in panel |

`SubscriptionState` is read once inside the "Ride"/"Get Pass" button's `onPressed` — it is not watched, so changing the subscription while this screen is open does not rebuild it. The check happens at tap time.

**Error handling:** If `fetchStationById` throws, `status = error` is set and a retry button is shown. If the bike fetch fails (inside `selectSlot`), `bikeDetailsCache[slotId]` is set to `null` and `notifyListeners()` is called — the panel still opens but without bike details, showing a fallback icon instead of a bike image.

---

## 9. Feature: Booking & Ride Start

### 9.1 Frontend — Screens & Flow

**Screen:** `BookingScreen` → `BookingContent`  
**Files:** [lib/ui/screens/booking/booking_screen.dart](lib/ui/screens/booking/booking_screen.dart), [lib/ui/screens/booking/view_model/booking_view_model.dart](lib/ui/screens/booking/view_model/booking_view_model.dart), [lib/ui/screens/booking/widgets/booking_content.dart](lib/ui/screens/booking/widgets/booking_content.dart), [lib/ui/utils/animation_utils.dart](lib/ui/utils/animation_utils.dart)  
**State involved:** `BookingViewModel` (scoped), `RideState` (global — written here), `SubscriptionState` (global — read at ViewModel creation)

`BookingScreen` receives `stationId` and `slotId` as constructor args. The `activeSubscription` is snapshotted from `SubscriptionState` once at ViewModel construction — it does not re-read it dynamically.

**User flow:**

```
Screen mounts
  → BookingViewModel._init() called in constructor
  → status = loading, notifyListeners()
  → await Future.wait([
      stationRepository.fetchStationById(stationId),
      bikeRepository.fetchBikeSlotById(slotId),
    ])
  → if bikeSlot.bikeId != null: await bikeRepository.fetchBikeById(bikeId)
  → station, selectedSlot, bikeDetails populated
  → status = success, notifyListeners()
  → BookingContent renders: bike image, station, slot card, pass card, swipe control

User taps "Change" link in slot card
  → BookingViewModel.changeSlot(newSlotId)
  → re-fetches slot + bike, notifies
  → BookingContent rebuilds with new slot data

User completes SwipeToRideControl gesture
  → SwipeToRideControl.onComplete fires
  → BookingContent calls:
      context.read<RideState>().startRide(ActiveRide(
        bike: bikeDetails,
        subscription: activeSubscription,
        startTime: DateTime.now(),
      ))
  → Navigator.pop(true)      ← signals StationDetailScreen to also pop
```

**SwipeToRideControl** (in `animation_utils.dart`):

- Draggable white thumb across a dark track (~250px wide)
- Releases before 100% → `AnimationController` snaps thumb back
- Reaches 100% → calls `onComplete` callback, no snap-back

**BookingViewModel state shape:**

```
BookingViewModel
  ├── station: Station?
  ├── selectedSlot: BikeSlot?
  ├── bikeDetails: Bike?
  ├── status: BookingStatus
  └── rideDurationLabel  → formatted string from activeSubscription.rideDuration
```

---

### 9.2 Backend — Models, Repos, Services

| Involved | Role |
| --- | --- |
| `StationRepository` | Re-fetches station for display (name, code) |
| `BikeRepository` | Fetches BikeSlot and Bike for the confirmed slot |
| `RideState` | Receives the new `ActiveRide` on swipe completion |
| `Station`, `BikeSlot`, `Bike` models | Displayed in booking confirmation UI |
| `ActiveRide` | Value object created at swipe time; held in `RideState` |
| `Subscription` | Passed in from `SubscriptionState.active` snapshot |

---

### 9.3 Database

```
GET /stations/STN01.json
GET /bikeSlots/STN01_slot_2.json
GET /bikes/BK01.json
```

These are the same reads already made by previous screens, but `BookingViewModel` re-fetches them independently — there is no shared cache between ViewModels.

**No write occurs in this feature.** Starting a ride is entirely in-memory (`RideState`). The database is not informed when a ride begins.

---

### 9.4 Frontend — Notifications & Updates

`BookingContent` calls `context.watch<BookingViewModel>()`. `RideState` is accessed via `context.read` only — inside the `onComplete` callback — so no rebuild on `RideState` changes here.

**Rebuild triggers:**

| Trigger | State change | Visual effect |
| --- | --- | --- |
| `_init()` starts | `status = loading` | Loading spinner |
| `_init()` succeeds | `station`, `selectedSlot`, `bikeDetails` set | Full booking form shown |
| `changeSlot()` completes | `selectedSlot`, `bikeDetails` updated | Slot card and bike image updated |

**Error handling:** If any fetch in `_init()` throws, `status = error` is set and a retry button is shown. `changeSlot()` has no error UI — if the bike fetch fails, `bikeDetails` stays null and the image falls back to a placeholder icon silently.

---

## 10. Feature: Active Ride & Completion

### 10.1 Frontend — Screens & Flow

**Primary widget:** `ActiveRideBanner` ([lib/ui/widgets/active_ride_banner.dart](lib/ui/widgets/active_ride_banner.dart))  
**Overlays:** `RideUnlockedOverlay`, `RideCompletedOverlay` (shown inside `RideContent`)  
**State involved:** `RideState` (global — both read and written here)

This feature has no dedicated screen. It lives entirely within `RideContent` (the map screen) and the shared `RideState`.

**Ride start flow (initiated from BookingScreen — see §9):**

```
RideState.startRide(ActiveRide) called
  → _ride = activeRide, notifyListeners()

RideContent (watching RideState) rebuilds:
  → isActive == true
  → bottom padding of map increases (banner space)
  → ActiveRideBanner slides in from bottom
  → RideUnlockedOverlay appears (AnimatedOpacity to 1.0)
  → Future.delayed(2s) → RideState.clearCompletion()  [clears overlay flag]
  → RideUnlockedOverlay fades out (AnimatedOpacity to 0.0)

ActiveRideBanner starts Timer.periodic(Duration(seconds: 1))
  → every tick: setState(() {}) on the banner's StatefulWidget
  → re-reads ActiveRide.remaining (computed from DateTime.now())
  → displays MM:SS countdown
  → progress bar width = remaining / rideDuration
  → progress bar turns red when remaining < 5 minutes
```

**Ride completion flow:**

```
User taps "Complete Ride" in ActiveRideBanner
  → context.read<RideState>().endRide()
  → _ride = null, _rideJustCompleted = true, notifyListeners()

RideContent rebuilds:
  → isActive == false → ActiveRideBanner disappears, map padding resets
  → rideJustCompleted == true → RideCompletedOverlay appears
  → Future.delayed(2s) → RideState.clearCompletion()
  → RideCompletedOverlay fades out
  → _rideJustCompleted = false, notifyListeners()
  → RideContent rebuilds: everything back to idle state
```

---

### 10.2 Backend — Models, Repos, Services

| Involved | Role |
| --- | --- |
| `RideState` | Sole source of truth for the active ride |
| `ActiveRide` | Value object carrying `Bike`, `Subscription`, `startTime` |
| `Bike` | Used for the bike name shown in the banner |
| `Subscription` | Provides `rideDuration` for the countdown |

No repository calls are made during this feature. All data was captured at ride start and embedded in `ActiveRide`.

---

### 10.3 Database

**No Firebase reads or writes occur during an active ride or at completion.**

The ride lifecycle is entirely in-memory. If the user closes and reopens the app mid-ride, the ride is lost. This is by design — there is no server-side ride session.

---

### 10.4 Frontend — Notifications & Updates

`RideContent` watches `RideState`. `ActiveRideBanner` also watches `RideState` but additionally uses its own `Timer.periodic` for the countdown — the timer calls `setState()` on the banner's `State` object, not on `RideState`, so the countdown ticks without polluting the global notifier.

**Rebuild triggers:**

| `notifyListeners()` source | Affected watchers | Visual effect |
| --- | --- | --- |
| `startRide()` | `RideContent`, `ActiveRideBanner` | Banner appears, overlay fades in |
| `clearCompletion()` (after unlock) | `RideContent` | Unlock overlay fades out |
| `endRide()` | `RideContent`, `ActiveRideBanner` | Banner disappears, completion overlay fades in |
| `clearCompletion()` (after complete) | `RideContent` | Completion overlay fades out |

**Error handling:** There is no error path in this feature — `startRide` and `endRide` are synchronous in-memory operations that cannot fail.

---

## 11. Feature: Subscription Management & Purchase

### 11.1 Frontend — Screens & Flow

**Screens:** `SubscriptionScreen` → `SubscriptionContent` → `PaymentScreen`  
**Files:** [lib/ui/screens/subscription/subscription_screen.dart](lib/ui/screens/subscription/subscription_screen.dart), [lib/ui/screens/subscription/view_model/subscription_view_model.dart](lib/ui/screens/subscription/view_model/subscription_view_model.dart), [lib/ui/screens/subscription/widgets/subscription_content.dart](lib/ui/screens/subscription/widgets/subscription_content.dart), [lib/ui/screens/payment/payment_screen.dart](lib/ui/screens/payment/payment_screen.dart)  
**State involved:** `SubscriptionViewModel` (scoped), `SubscriptionState` (global — both read and written here)

`SubscriptionScreen` uses a **local `Navigator`** with two named routes, keeping the payment sub-flow self-contained:

| Route key | Widget |
| --- | --- |
| `SubscriptionRoutes.root` | `SubscriptionContent` |
| `SubscriptionRoutes.payment` | `PaymentScreen` |

**Browse & select flow:**

```
SubscriptionScreen mounts
  → SubscriptionViewModel._init() called
  → await subscriptionRepository.fetchSubscriptions()
  → subscriptions = result, notifyListeners()
  → await subscriptionState.loadActive(subscriptions)  [rehydrates if not already done]
  → SubscriptionContent renders: plan tiles

User taps a SubscriptionTile
  → SubscriptionViewModel.selectSubscription(id)
  → selectedSubscriptionId = id, notifyListeners()
  → tile border changes to primary colour
  → "Next" button enables

User taps "Next"
  → local Navigator.pushNamed(SubscriptionRoutes.payment,
      arguments: viewModel.selectedSubscription)
  → PaymentScreen pushes onto local stack
```

**Payment flow:**

```
PaymentScreen renders summary card:
  → plan name, start = today, expiry = today + subscription.duration, total price

User taps "Pay"
  → _isLoading = true, setState()  [local StatefulWidget state — no ViewModel]
  → await Future.delayed(Duration(milliseconds: 600))  [simulated processing]
  → context.read<SubscriptionState>().setActive(subscription)
      → await subscriptionRepository.saveActiveSubscriptionId(subscription.id)
      → _active = subscription, notifyListeners()
  → local Navigator.pop()
  → SubscriptionContent rebuilds: selected tile shows "Current Active Plan" banner
```

**Cancel flow:**

```
User taps "Cancel Subscription" (visible only when SubscriptionState.hasActive)
  → context.read<SubscriptionState>().clear()
      → await subscriptionRepository.clearActiveSubscriptionId()
      → _active = null, notifyListeners()
  → SubscriptionContent rebuilds: banner removed, cancel button hidden
```

---

### 11.2 Backend — Models, Repos, Services

| Involved | Role |
| --- | --- |
| `SubscriptionRepository` | Fetches plan list; saves/clears persisted active ID |
| `SubscriptionState` | Global holder of active subscription; updated on purchase/cancel |
| `SubscriptionViewModel` | Scoped: holds plan list and current selection |
| `Subscription` model | Domain object passed to PaymentScreen and stored in state |
| `SubscriptionDto` | Parses Firebase JSON; converts `duration` seconds → `Duration` |

---

### 11.3 Database

```
GET /subscriptions.json
  → {
      "sub_day":     { "label": "Day Pass",     "price": 2.0,  "duration": 86400,  "rideDuration": 3600  },
      "sub_monthly": { "label": "Monthly Pass",  "price": 15.0, "duration": 2592000,"rideDuration": 7200  },
      "sub_annual":  { "label": "Annual Pass",   "price": 99.0, "duration": 31536000,"rideDuration": 7200 }
    }

PUT /users/demo_user/activeSubscriptionId.json
  body: "sub_monthly"
  → replaces whatever scalar value was there (PUT, not PATCH, because target is a scalar)

DELETE /users/demo_user/activeSubscriptionId.json
  → removes the node entirely (Firebase returns null on subsequent GET)
```

---

### 11.4 Frontend — Notifications & Updates

`SubscriptionContent` calls `context.watch<SubscriptionViewModel>()` and `context.watch<SubscriptionState>()`. Both can trigger rebuilds independently.

**Rebuild triggers:**

| `notifyListeners()` source | Affected watchers | Visual effect |
| --- | --- | --- |
| `_init()` fetches plans | `SubscriptionViewModel` consumers | Plan tiles rendered |
| `selectSubscription()` | `SubscriptionViewModel` consumers | Selected tile highlighted, "Next" enabled |
| `setActive()` (after payment) | `SubscriptionState` consumers everywhere | "Current Active Plan" banner; StationDetail now shows "Ride" |
| `clear()` (cancel) | `SubscriptionState` consumers everywhere | Banner removed; StationDetail reverts to "Get Pass" |

`PaymentScreen` is a `StatefulWidget` with its own local `_isLoading` bool — it does not use a ViewModel. The loading state during simulated payment is local (`setState()`), while the successful result is pushed up to the global `SubscriptionState`.

**Error handling:**

- `_init()` in `SubscriptionViewModel`: if `fetchSubscriptions()` throws, `status = error`, retry button shown.
- `setActive()` in `SubscriptionState`: if `saveActiveSubscriptionId()` throws, `_active` is still set in memory and `notifyListeners()` still fires — the UI considers the subscription active even if persistence failed. There is no rollback.
- `clear()` in `SubscriptionState`: same pattern — memory is cleared even if the Firebase DELETE fails.

---

## 12. Navigation Reference

### Top-level Navigator (`MyApp`)

```
MyApp
├── Scaffold with BottomNavigationBar
│     ├── [index 0] RideScreen
│     └── [index 1] SubscriptionScreen
│
└── onGenerateRoute:
      '/subscription' → SubscriptionScreen
```

### Full Navigation Graph

```
RideScreen
  └── tap station pin
        → push StationDetailScreen(stationId)
              └── tap "Ride"
                    → push BookingScreen(stationId, slotId)
                          └── swipe complete
                                → RideState.startRide()
                                → pop(true)               ← StationDetailScreen receives true
                          └── pop(null) on back
                    → StationDetail receives true → pop()  ← lands on map with ride active
              └── tap "Get Pass"
                    → pushNamed('/subscription')

SubscriptionScreen  (owns its own local Navigator)
  └── SubscriptionContent
        └── tap "Next"
              → local push PaymentScreen(subscription)
                    └── tap "Pay"
                          → SubscriptionState.setActive()
                          → local pop()                   ← back to SubscriptionContent
```

### Return Value Chain

`BookingScreen.pop(true)` → `StationDetailScreen` checks the awaited result:

- `result == true` → `Navigator.pop()` — user lands on the map
- `result == null` (back button) → stays on StationDetail

---

## 13. Theme & Styling

**File:** [lib/ui/theme/theme.dart](lib/ui/theme/theme.dart)

### Color Palette

| Token | Hex | Usage |
| --- | --- | --- |
| `AppColors.primary` | `#FF5948` | Buttons, selected borders, progress bars |
| `AppColors.neutralDark` | `#054752` | Primary text |
| `AppColors.neutral` | `#3D5C62` | Icons (normal) |
| `AppColors.neutralLight` | `#708C91` | Secondary text |
| `AppColors.neutralLighter` | `#92A7AB` | Icons (light state) |
| `AppColors.greyLight` | `#E2E2E2` | Disabled, dividers |

Semantic getters: `.text`, `.textLight`, `.iconNormal`, `.iconLight`, `.disabled`

### Typography

Font: **Jost** via `google_fonts`

| Scale | Size | Weight | Usage |
| --- | --- | --- | --- |
| Heading | 40px | w500 | Screen titles |
| Body | 30px | w400 | General content |
| Label | 20px | w400 | Tiles, badges |

### ThemeData

```dart
ThemeData(
  primaryColor: AppColors.primary,
  scaffoldBackgroundColor: Colors.white,
  textTheme: GoogleFonts.jostTextTheme(),
  primaryTextTheme: GoogleFonts.jostTextTheme(),
)
```

### Dependencies

```yaml
http: ^1.6.0          # Firebase REST API calls (no Firebase SDK)
provider: ^6.1.2      # State management + dependency injection
flutter_map: ^7.0.2   # Map widget (CartoDB tiles, no API key required)
latlong2: ^0.9.1      # LatLng coordinate type used by flutter_map
google_fonts: ^6.2.1  # Jost font family
```
