# VeloBodia — Architecture Documentation

> Bike-sharing Flutter app. Dart SDK ^3.10.4. State management via **Provider + ChangeNotifier**. Data via **Firebase Realtime Database REST API**.

---

## Table of Contents

1. [Directory Structure](#1-directory-structure)
2. [Dependency Injection Map](#2-dependency-injection-map)
3. [Global State](#3-global-state)
4. [Data Layer](#4-data-layer)
5. [Domain Models](#5-domain-models)
6. [Screen & ViewModel Architecture](#6-screen--viewmodel-architecture)
7. [Navigation Flow](#7-navigation-flow)
8. [Reusable Widgets](#8-reusable-widgets)
9. [Theme & Styling](#9-theme--styling)
10. [Full Data Flow](#10-full-data-flow)
11. [Key Patterns Summary](#11-key-patterns-summary)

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
    │   └── theme.dart                      # AppColors + ThemeData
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

All injection happens via Flutter's **Provider** package. There is a single injection root at `MyApp` in `main_common.dart`, which receives a `providers` list built in the flavor entry file.

### Injection Root — `main_common.dart`

```dart
runApp(
  MultiProvider(
    providers: devProviders,   // ← injected from main_dev.dart
    child: MyApp(),
  ),
)
```

### Provider List — `main_dev.dart`

| Provider Type | Type Token | Concrete Implementation |
| --- | --- | --- |
| `Provider<BikeRepository>` | `BikeRepository` | `BikeRepositoryFirebase` |
| `Provider<StationRepository>` | `StationRepository` | `StationRepositoryFirebase` |
| `Provider<SubscriptionRepository>` | `SubscriptionRepository` | `SubscriptionRepositoryFirebase` |
| `ChangeNotifierProvider<AppSettingsState>` | `AppSettingsState` | `AppSettingsState()` |
| `ChangeNotifierProvider<SubscriptionState>` | `SubscriptionState` | `SubscriptionState(repo)` |
| `ChangeNotifierProvider<RideState>` | `RideState` | `RideState()` |

`SubscriptionState` receives `SubscriptionRepository` via `context.read<SubscriptionRepository>()` inside its own provider's `create` callback — so it depends on the repository being registered above it in the list.

### Screen-level Injection

Each screen wraps its content in a local `ChangeNotifierProvider` that creates the ViewModel. The ViewModel receives repository/state dependencies via `context.read<T>()` at creation time.

| Screen | ViewModel | Dependencies injected into ViewModel |
| --- | --- | --- |
| `RideScreen` | `RideViewModel` | `StationRepository` |
| `StationDetailScreen` | `StationDetailViewModel` | `StationRepository`, `BikeRepository`, `stationId` (arg) |
| `BookingScreen` | `BookingViewModel` | `StationRepository`, `BikeRepository`, `SubscriptionState`, `stationId`, `slotId` (args) |
| `SubscriptionScreen` | `SubscriptionViewModel` | `SubscriptionRepository`, `SubscriptionState` |

Pattern used in every screen:

```dart
// e.g. ride_screen.dart
ChangeNotifierProvider(
  create: (context) => RideViewModel(
    stationRepository: context.read<StationRepository>(),
  ),
  child: const RideContent(),
)
```

The content widget then reads the ViewModel with:

```dart
context.watch<RideViewModel>()   // rebuilds on notifyListeners()
context.read<RideViewModel>()    // one-off call, no rebuild
```

---

## 3. Global State

Three `ChangeNotifier` classes live at the app root and are accessible from any widget in the tree.

### `RideState` — `lib/ui/states/ride_state.dart`

Tracks the single in-progress ride.

```
ActiveRide
  ├── bike: Bike
  ├── subscription: Subscription
  ├── startTime: DateTime
  ├── elapsed → Duration  (DateTime.now() - startTime)
  └── remaining → Duration  (subscription.rideDuration - elapsed)

RideState (ChangeNotifier)
  ├── _ride: ActiveRide?
  ├── _rideJustCompleted: bool
  ├── startRide(ActiveRide)   → sets _ride, notifies
  ├── endRide()               → clears _ride, sets _rideJustCompleted=true, notifies
  └── clearCompletion()       → clears _rideJustCompleted, notifies
```

**Who reads it:**
- `RideContent` — watches to show overlays and banner
- `ActiveRideBanner` — watches for time display + complete button
- `StationDetailContent` — reads to guard "Ride" button
- `BookingContent` — reads to call `startRide()` on swipe

### `SubscriptionState` — `lib/ui/states/subscription_state.dart`

Tracks which subscription is currently active. Delegates persistence to `SubscriptionRepository`.

```
SubscriptionState (ChangeNotifier)
  ├── _active: Subscription?
  ├── active → Subscription?
  ├── hasActive → bool
  ├── isActiveId(String id) → bool
  ├── setActive(Subscription)   → saves to repo + notifies
  ├── loadActive(List<Subscription>)  → reads persisted ID, hydrates model
  └── clear()                   → clears from repo + notifies
```

**Who reads it:**
- `StationDetailContent` — checks `hasActive` to decide "Get Pass" vs "Ride" button
- `BookingViewModel` — passes `activeSubscription` to `ActiveRide`
- `SubscriptionViewModel` — calls `loadActive()` on init; calls `clear()` on cancel
- `SubscriptionContent` — watches for "Current Active Plan" banner and cancel button
- `PaymentScreen` — calls `setActive()` after payment

**Persistence:** Active subscription ID is stored via `SubscriptionRepository.saveActiveSubscriptionId()` (Firebase path: `/users/demo_user/activeSubscriptionId.json`). On app launch, `MyApp._loadPersistedSubscription()` rehydrates it.

### `AppSettingsState` — `lib/ui/states/settings_state.dart`

Minimal settings holder. Currently only accent color.

```
AppSettingsState (ChangeNotifier)
  ├── _accentColor: Color  (default: #FF5948)
  ├── accentColor → Color
  └── updateAccentColor(Color)  → notifies
```

---

## 4. Data Layer

### Firebase Configuration — `lib/data/config/firebase_config.dart`

All HTTP calls go to Firebase Realtime Database REST endpoints. No Firebase SDK — raw `http` package only.

```
Base URI: https://velobodia-default-rtdb.asia-southeast1.firebasedatabase.app

Endpoints:
  GET  /bikes.json
  GET  /bikeSlots.json
  GET  /stations.json
  GET  /subscriptions.json
  GET  /users/demo_user/activeSubscriptionId.json
  PUT  /users/demo_user/activeSubscriptionId.json
  DEL  /users/demo_user/activeSubscriptionId.json
```

### Repository Interfaces

Each repository is an abstract class — the concrete implementation is swapped at the injection root.

#### `BikeRepository`

```dart
abstract class BikeRepository {
  Future<List<Bike>>     fetchBikes();
  Future<Bike?>          fetchBikeById(String id);
  Future<List<BikeSlot>> fetchBikeSlots();
  Future<BikeSlot?>      fetchBikeSlotById(String id);
}
```

#### `StationRepository`

```dart
abstract class StationRepository {
  Future<List<Station>> fetchStations();
  Future<Station?>      fetchStationById(String id);
}
```

Note: `StationRepositoryFirebase` fetches stations **and** bike slots, then correlates them by ID prefix to populate `station.slots`.

#### `SubscriptionRepository`

```dart
abstract class SubscriptionRepository {
  Future<String?>          fetchActiveSubscriptionId();
  Future<void>             saveActiveSubscriptionId(String id);
  Future<void>             clearActiveSubscriptionId();
  Future<List<Subscription>> fetchSubscriptions();
}
```

### DTOs

DTOs live in `lib/data/dtos/` and handle the translation between Firebase JSON maps and domain models. Each DTO has a static `fromJson(Map<String, dynamic>)` factory and a `toJson()` method.

| DTO | Domain Model | Notable mapping |
| --- | --- | --- |
| `BikeDto` | `Bike` | Flat fields: id, name, imageUrl |
| `BikeSlotDto` | `BikeSlot` | Includes nested `BikeDto` if bike data present |
| `StationDto` | `Station` | Joins with BikeSlot list by ID prefix |
| `SubscriptionDto` | `Subscription` | `duration` stored as seconds integer |

### Mock Implementations

Both `*Mock` classes exist for offline/test use. `StationRepositoryMock` contains 21 hardcoded stations in Phnom Penh. Mock repositories simulate a 3-second network delay via `Future.delayed`.

---

## 5. Domain Models

### `Bike` — `lib/model/bike/bike.dart`

```dart
class Bike {
  final String id;
  final String name;
  final String imageUrl;
}
```

### `BikeSlot` — `lib/model/bike_slot/bike_slot.dart`

```dart
class BikeSlot {
  final String  id;
  final String  slotNumber;
  final bool    isAvailable;
  final Bike?   bike;         // nested model (may be null)
  final String? bikeId;       // redundant flat fields kept for Firebase shape
  final String? bikeName;
  final String? bikeImage;
}
```

### `Station` — `lib/model/station/station.dart`

```dart
class Station {
  final String       id;
  final String       name;
  final double       latitude;
  final double       longitude;
  final int          totalSlots;
  final int          availableSlots;
  final List<BikeSlot> slots;
  final BikeSlot?    bikeslot;  // unused, kept for schema compatibility
}
```

### `Subscription` — `lib/model/subscription/subscription.dart`

```dart
class Subscription {
  final String   id;
  final String   label;         // "Day Pass", "Monthly Pass", etc.
  final String   description;
  final double   price;
  final Duration duration;      // how long the pass is valid
  final Duration rideDuration;  // max time per individual ride
}
```

---

## 6. Screen & ViewModel Architecture

The app uses **MVVM** at the screen level. Each screen owns a `ChangeNotifier` ViewModel that holds async state and business logic. Content widgets are pure UI that read from the ViewModel.

```
Screen (StatelessWidget)
  └── ChangeNotifierProvider<ViewModel>
        └── Content (StatelessWidget or StatefulWidget)
              ├── context.watch<ViewModel>()  → reactive UI
              └── context.read<ViewModel>()   → event handlers
```

---

### RideScreen

**Files:** [lib/ui/screens/ride/ride_screen.dart](lib/ui/screens/ride/ride_screen.dart), [lib/ui/screens/ride/view_model/ride_view_model.dart](lib/ui/screens/ride/view_model/ride_view_model.dart), [lib/ui/screens/ride/widgets/ride_content.dart](lib/ui/screens/ride/widgets/ride_content.dart)

**Purpose:** Home tab. Displays a full-screen map of stations with search.

**RideViewModel state:**

```
enum RideStatus { loading, success, error }

RideViewModel (ChangeNotifier)
  ├── stations: List<Station>
  ├── _searchQuery: String
  ├── _focusTarget: LatLng?
  ├── _focusTick: int            (version counter for MapController.move)
  ├── status: RideStatus
  ├── errorMessage: String?
  ├── filteredStations → List<Station>  (filters by name/id matching _searchQuery)
  ├── phnomPenhCenter → LatLng(11.5564, 104.9282)
  ├── _init()                    → fetchStations(), notifies
  ├── retry()                    → re-runs _init()
  ├── updateSearchQuery(String)  → sets _searchQuery, notifies
  ├── focusOnStation(Station)    → sets _focusTarget + increments tick, notifies
  └── selectStationFromMap(Station) → pushes StationDetailScreen
```

**RideContent responsibilities:**
- `FlutterMap` with CartoDB tile layer and `RideStationMarkersWidget`
- Search text field — calls `updateSearchQuery()` on change
- Dropdown of `filteredStations` — calls `focusOnStation()` on tap
- Watches `RideState` for `isActive` — raises map bottom padding, shows `ActiveRideBanner`
- Watches `RideState` for `rideJustUnlocked` → shows `RideUnlockedOverlay`
- Watches `RideState` for `rideJustCompleted` → shows `RideCompletedOverlay`

---

### StationDetailScreen

**Files:** [lib/ui/screens/station_detail/station_detail_screen.dart](lib/ui/screens/station_detail/station_detail_screen.dart), [lib/ui/screens/station_detail/view_model/station_detail_view_model.dart](lib/ui/screens/station_detail/view_model/station_detail_view_model.dart), [lib/ui/screens/station_detail/widgets/station_detail_content.dart](lib/ui/screens/station_detail/widgets/station_detail_content.dart)

**Purpose:** Shows all bike slots at a station; allows slot selection and booking.

**Receives via constructor:** `stationId: String`

**StationDetailViewModel state:**

```
enum StationStatus { loading, success, error }

StationDetailViewModel (ChangeNotifier)
  ├── station: Station?
  ├── selectedSlotId: String?
  ├── bikeDetailsCache: Map<String, Bike?>
  ├── slots → List<BikeSlot>   (filters station.slots to available only)
  ├── selectedSlot → BikeSlot?
  ├── _init()                  → fetchStationById(), notifies
  └── selectSlot(String slotId) → loads bike via fetchBikeById(), caches, notifies
```

**StationDetailContent responsibilities:**
- Station name, coordinates, available/total pill badges
- Scrollable list of `StationDetailTile` per slot
- Tapping a tile calls `selectSlot(slotId)`
- Bottom panel slides in when `selectedSlot != null`:
  - If `SubscriptionState.hasActive` → **"Ride"** button → push `BookingScreen`
  - If no subscription → **"Get Pass"** button → push `/subscription` named route

---

### BookingScreen

**Files:** [lib/ui/screens/booking/booking_screen.dart](lib/ui/screens/booking/booking_screen.dart), [lib/ui/screens/booking/view_model/booking_view_model.dart](lib/ui/screens/booking/view_model/booking_view_model.dart), [lib/ui/screens/booking/widgets/booking_content.dart](lib/ui/screens/booking/widgets/booking_content.dart)

**Purpose:** Booking confirmation. Displays bike details and subscription info before the ride starts.

**Receives via constructor:** `stationId: String`, `slotId: String`

**BookingViewModel state:**

```
enum BookingStatus { loading, success, error }

BookingViewModel (ChangeNotifier)
  ├── station: Station?
  ├── selectedSlot: BikeSlot?
  ├── bikeDetails: Bike?
  ├── rideDurationLabel → String  (from activeSubscription.rideDuration)
  ├── _init()                     → parallel fetch of station + slot + bike
  └── changeSlot(String newSlotId) → re-fetches slot + bike, notifies
```

`activeSubscription` comes from `context.read<SubscriptionState>().active` at ViewModel creation time.

**BookingContent responsibilities:**
- Bike image (`Image.network` with icon fallback)
- Station name + code
- `BookingDetailCard` with selected slot + "Change" link
- `PassCard` with subscription label, duration, price
- `SwipeToRideControl` at bottom:
  - On complete: calls `RideState.startRide(ActiveRide(...))` then `Navigator.pop(true)`

---

### SubscriptionScreen

**Files:** [lib/ui/screens/subscription/subscription_screen.dart](lib/ui/screens/subscription/subscription_screen.dart), [lib/ui/screens/subscription/view_model/subscription_view_model.dart](lib/ui/screens/subscription/view_model/subscription_view_model.dart), [lib/ui/screens/subscription/widgets/subscription_content.dart](lib/ui/screens/subscription/widgets/subscription_content.dart)

**Purpose:** Browse and purchase subscription passes. Second bottom nav tab.

**Uses a local `Navigator`** with two named routes:

| Route key | Widget |
| --- | --- |
| `SubscriptionRoutes.root` | `SubscriptionContent` |
| `SubscriptionRoutes.payment` | `PaymentScreen` |

**SubscriptionViewModel state:**

```
enum SubscriptionStatus { loading, success, error }

SubscriptionViewModel (ChangeNotifier)
  ├── subscriptions: List<Subscription>
  ├── selectedSubscriptionId: String?
  ├── selectedSubscription → Subscription?
  ├── _init()                       → fetchSubscriptions() + loadActive()
  └── selectSubscription(String id) → sets selectedSubscriptionId, notifies
```

**SubscriptionContent responsibilities:**
- Header illustration
- List of `SubscriptionTile` — tapping calls `selectSubscription(id)`
- "Current Active Plan" banner on active tile
- "Cancel Subscription" button (only if `SubscriptionState.hasActive`) — calls `SubscriptionState.clear()`
- "Next" button (enabled when selection made) — pushes `SubscriptionRoutes.payment`

---

### PaymentScreen

**File:** [lib/ui/screens/payment/payment_screen.dart](lib/ui/screens/payment/payment_screen.dart)

**Purpose:** Payment confirmation and subscription activation. **Stateful widget** (no ViewModel).

**Receives via constructor:** `subscription: Subscription`

**Responsibilities:**
- Summary card: plan name, start date, expiry date, total due
- "Pay" button: 600ms simulated delay, then:
  1. `context.read<SubscriptionState>().setActive(subscription)`
  2. `Navigator.pop()`

---

## 7. Navigation Flow

The app uses standard Flutter `Navigator` (push/pop). No named routes except for the subscription sub-navigator and one `onGenerateRoute` handler.

### Top-level Navigator

Defined in `MyApp` (`main_common.dart`).

```
MyApp
├── Scaffold (bottom nav)
│     ├── [0] RideScreen
│     └── [1] SubscriptionScreen
│
└── onGenerateRoute:
      '/subscription' → SubscriptionScreen(initialTab: 1)
```

### Full Navigation Graph

```
RideScreen
  └── [tap station pin]
        → Navigator.push(StationDetailScreen(stationId))
              └── [tap "Ride" on selected slot]
                    → Navigator.push(BookingScreen(stationId, slotId))
                          └── [swipe complete]
                                → RideState.startRide()
                                → Navigator.pop(true)          ← returns to StationDetail
                    
              └── [tap "Get Pass"]
                    → Navigator.pushNamed('/subscription')

SubscriptionScreen  (has its own local Navigator)
  └── SubscriptionContent
        └── [tap "Next"]
              → local Navigator.pushNamed(SubscriptionRoutes.payment)
                    → PaymentScreen
                          └── [tap "Pay"]
                                → SubscriptionState.setActive()
                                → Navigator.pop()              ← returns to SubscriptionContent
```

### Return Value Propagation

`BookingScreen` pops with `true` when a ride is started. `StationDetailScreen` checks this return value and closes itself too, so the user lands back on the map with the ride active.

---

## 8. Reusable Widgets

### `ActiveRideBanner` — `lib/ui/widgets/active_ride_banner.dart`

Global banner shown at the bottom of the map while a ride is active.

- Reads `RideState` via `context.watch`
- Updates every **1 second** via `Timer.periodic`
- Displays: bike name, remaining time (MM:SS), progress bar
- Progress bar turns red when < 5 minutes remain
- "Complete Ride" button calls `RideState.endRide()`

### `RideMapWidget` — `lib/ui/widgets/ride_map_widget.dart`

Wraps `flutter_map`'s `FlutterMap` with CartoDB tile layer.

- Contains `RideStationMarkersWidget` and `CurrentLocationButton`
- Accepts a `MapController` from the parent
- Bottom padding animates up when `RideState.isActive` to avoid overlap with banner

### `RideStationMarkersWidget` — `lib/ui/widgets/ride_station_markers_widget.dart`

Renders a `MarkerLayer` of station pins.

- Red pin: station has available bikes
- Grey pin: no available bikes
- Badge shows available bike count
- Tap calls the passed `onStationSelected` callback

### `RideUnlockedOverlay` — `lib/ui/widgets/ride_unlocked_overlay.dart`

Full-screen `AnimatedOpacity` overlay shown for ~2 seconds when a ride starts.

- Green checkmark icon, "Ride Unlocked!" title
- `IgnorePointer` wraps it so map remains interactive underneath
- Parent clears it by calling `RideState.clearCompletion()` after delay

### `RideCompletedOverlay` — `lib/ui/widgets/ride_completed_overlay.dart`

Same pattern as unlocked overlay, shown when `RideState.rideJustCompleted == true`.

- Red flag icon, "Ride Complete!" title

### `CurrentLocationButton` — `lib/ui/widgets/current_location_button.dart`

Floating circular button. Resets the map's `MapController` to Phnom Penh center at default zoom (14).

### `SwipeToRideControl` — `lib/ui/utils/animation_utils.dart`

Custom horizontal swipe gesture widget used in `BookingContent`.

- Draggable white thumb across a dark track
- Progress completes at ~250 logical pixels of drag
- Incomplete drag snaps back via animation
- On full completion: calls the `onComplete` callback
- Callback triggers `RideState.startRide()` in parent

### `SubscriptionTile` — `lib/ui/screens/subscription/widgets/subscription_tile.dart`

Card for a subscription plan.

- Selected state changes border to `AppColors.primary`
- Shows "Current Active Plan" ribbon if `SubscriptionState.isActiveId(id)`
- Displays label, description, formatted price

### `BookingDetailTile` / `BookingDetailCard` — `lib/ui/screens/booking/widgets/booking_detail_tile.dart`

Shows the selected slot info inside BookingScreen. Includes a "Change" link that triggers `BookingViewModel.changeSlot()`.

**PassCard** (nested widget in same file): Displays the active subscription info (label, duration, price) with a wallet icon.

---

## 9. Theme & Styling

**File:** [lib/ui/theme/theme.dart](lib/ui/theme/theme.dart)

### Color Palette

| Token | Hex | Usage |
| --- | --- | --- |
| `AppColors.primary` | `#FF5948` | Buttons, selected borders, active indicators |
| `AppColors.neutralDark` | `#054752` | Primary text |
| `AppColors.neutral` | `#3D5C62` | Icons (normal) |
| `AppColors.neutralLight` | `#708C91` | Secondary text |
| `AppColors.neutralLighter` | `#92A7AB` | Icons (light) |
| `AppColors.greyLight` | `#E2E2E2` | Disabled states, dividers |

Semantic getters: `.text`, `.textLight`, `.iconNormal`, `.iconLight`, `.disabled`

### Typography

Font family: **Jost** (via `google_fonts`)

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

---

## 10. Full Data Flow

### App Launch

```
main_dev.dart
  → runApp(MultiProvider(devProviders, child: MyApp()))
  
MyApp.initState()
  → SubscriptionRepository.fetchSubscriptions()
  → SubscriptionState.loadActive(subscriptions)
      → reads persisted ID from Firebase
      → hydrates _active with matching Subscription model
```

### Tab 1: Ride → Book → Start Ride

```
RideScreen mounts
  → RideViewModel._init()
  → StationRepository.fetchStations()
  → stations populated, map renders

User taps station marker
  → Navigator.push(StationDetailScreen(stationId))
  → StationDetailViewModel._init()
  → StationRepository.fetchStationById(stationId)
  → station + slots rendered

User taps bike slot
  → StationDetailViewModel.selectSlot(slotId)
  → BikeRepository.fetchBikeById(bikeId)  [cached in bikeDetailsCache]
  → bottom panel slides in

User taps "Ride"
  → SubscriptionState.hasActive == true  (guard check)
  → Navigator.push(BookingScreen(stationId, slotId))
  → BookingViewModel._init()
  → parallel: fetchStationById() + fetchBikeSlotById() + fetchBikeById()
  → booking confirmation UI shown

User swipes SwipeToRideControl to 100%
  → SwipeToRideControl.onComplete()
  → RideState.startRide(ActiveRide(bike, subscription, DateTime.now()))
  → Navigator.pop(true)
  → StationDetailScreen receives true → pops itself
  → RideContent watches RideState.isActive == true
  → RideUnlockedOverlay fades in, fades out after 2s
  → ActiveRideBanner appears at map bottom
  → Timer.periodic(1s) updates remaining time display
```

### Tab 1: Complete Ride

```
User taps "Complete Ride" in ActiveRideBanner
  → RideState.endRide()
  → _rideJustCompleted = true, _ride = null
  → RideCompletedOverlay fades in, fades out after 2s
  → RideState.clearCompletion()
  → ActiveRideBanner disappears
```

### Tab 2: Purchase Subscription

```
SubscriptionScreen mounts
  → SubscriptionViewModel._init()
  → SubscriptionRepository.fetchSubscriptions()
  → SubscriptionState.loadActive(subscriptions)

User taps a plan
  → SubscriptionViewModel.selectSubscription(id)

User taps "Next"
  → local Navigator.pushNamed(SubscriptionRoutes.payment, arguments: subscription)
  → PaymentScreen renders summary

User taps "Pay"
  → 600ms delay (simulated processing)
  → SubscriptionState.setActive(subscription)
      → SubscriptionRepository.saveActiveSubscriptionId(id)  [Firebase PUT]
  → Navigator.pop()
  → SubscriptionContent shows "Current Active Plan" banner
```

---

## 11. Key Patterns Summary

| Pattern | Where used | Why |
| --- | --- | --- |
| **MultiProvider at root** | `main_common.dart` | Single injection point for app-wide dependencies |
| **Abstract repository + concrete impl** | `data/repositories/` | Swap Firebase ↔ Mock without touching UI |
| **ChangeNotifierProvider per screen** | Every screen file | Scoped ViewModel lifetime tied to screen |
| **MVVM** | All screens | Separates async/business logic from pure UI |
| **DTO layer** | `data/dtos/` | Isolates Firebase JSON shape from domain models |
| **Local Navigator** | `SubscriptionScreen` | Self-contained payment sub-flow |
| **Timer.periodic** | `ActiveRideBanner` | 1-second live countdown without reactive stream |
| **pop(true) return value** | `BookingScreen → StationDetailScreen` | Signal to chain-pop after ride start |
| **Flavor entry files** | `main_dev.dart` | Swap repository implementations per build flavor |

---

## Dependencies

```yaml
http: ^1.6.0          # Firebase REST API calls
provider: ^6.1.2      # State management + DI
flutter_map: ^7.0.2   # OpenStreetMap-based map widget
latlong2: ^0.9.1      # LatLng coordinate type
google_fonts: ^6.2.1  # Jost font
```

Map tiles: CartoDB (no API key required).
