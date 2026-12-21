# BookMyDOC

A modern, minimal, and responsive doctor appointment booking mobile application built with **Flutter**, **Material Design 3**, and **Provider** for a Frontend Intern Practical Assessment.

Patients can browse trusted specialists, search by doctor name, filter by medical specialty in real time, inspect appointment slots grouped by date, and book appointments safely without duplicates or external backend dependencies.

---

## Features

### Mandatory Assessment Features
- **Doctor Directory (`DoctorListScreen`)**
  - Custom BookMyDOC logo and branding
  - *"Find your doctor"* header and subtitle
  - Real-time search bar with clear button
  - Horizontally scrollable specialty filter chips (`All`, `Cardiology`, `Dermatology`, `Pediatrics`, `Orthopedics`, `General Medicine`)
  - Simultaneous search and specialty filtering
  - Doctor cards with avatar, initials, specialty badge, years of experience, consultation fee, slot availability indicator, and **View Slots** button
  - Responsive single-column mobile layout and two-column tablet layout
  - Pull-to-refresh support
  - Friendly empty state when no matching doctors are found
- **Doctor Details (`DoctorDetailScreen`)**
  - Doctor profile summary card (avatar, specialty, experience, consultation fee)
  - Appointment slots grouped chronologically by date
  - Available slots as selectable Medical Teal-outlined buttons
  - Booked slots as disabled grey buttons that cannot be tapped
  - Available / Booked status legend
  - Friendly empty state for doctors with no slots (e.g., *Dr. Kiran Patel*)
  - Clear notice banner when all slots are booked (e.g., *Dr. Suresh Kumar*)
- **Booking Confirmation (`BookingSheet`)**
  - Modern modal bottom sheet displaying doctor name, specialty, date, time, and consultation fee
  - Patient details form with validation:
    - **Patient Name**: required, cannot contain only whitespace
    - **Phone Number**: required, exactly 10 numeric digits
    - **Reason for Visit**: optional
  - Loading indicator during simulated booking request
  - Duplicate submission guard and immediate slot disabling via Provider
  - Booking state preserved across navigation and simulated data reloads
- **Booking Success (`BookingSuccessScreen`)**
  - Animated success checkmark
  - *"Appointment Confirmed!"* heading
  - Complete summary card (doctor, date, time, patient name, consultation fee)
  - Actions: **View My Appointments**, **Back to Home**, and **Back to Doctor Details**
- **Reusable UI States**
  - `LoadingWidget`: animated pulsing skeleton cards (or optional spinner)
  - `EmptyWidget`: icon, message, and optional action button
  - `AppErrorWidget`: error message with **Retry** button
  - Deterministic **Simulate API Error** option inside the home screen overflow menu (`⋮`)

### Bonus Features
- **My Appointments (`MyAppointmentsScreen`)**: lists all appointments booked during the current session with confirmed status badge, patient info, date, time, reason, fee, and empty state.
- **Light & Dark Theme Support**: toggle directly from the AppBar with accessible contrast in both themes.
- **Responsive Mobile & Tablet Layouts**: adapts gracefully at the 700px breakpoint with capped reading width.

---

## Technology Stack

- **Flutter** (latest stable, Material Design 3)
- **Dart** with sound null safety (`>=3.6.0 <4.0.0`)
- **Provider** (`^6.1.2`) with `ChangeNotifier` for state management
- **Local JSON assets** (`assets/doctors.json`) for mock data
- **Async / Future / `Future.delayed`** for simulated API calls
- **Flutter `Form` & `TextFormField`** for validation
- **No external backend, Firebase, auth, or paid packages**

> **Typography note:** The theme specifies `fontFamily: 'Inter'` without bundling a font file or adding `google_fonts`, ensuring offline-safe tests and minimal dependencies. On devices without Inter installed, Flutter falls back cleanly to the platform sans-serif font (Roboto / SF). You can optionally bundle Inter `.ttf` files under `assets/fonts/` and register them in `pubspec.yaml`.

---

## Folder Structure

```text
bookmydoc/
├── assets/
│   └── doctors.json
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── appointment.dart
│   │   ├── doctor.dart
│   │   └── slot.dart
│   ├── providers/
│   │   └── doctor_provider.dart
│   ├── screens/
│   │   ├── booking_success_screen.dart
│   │   ├── doctor_detail_screen.dart
│   │   ├── doctor_list_screen.dart
│   │   └── my_appointments_screen.dart
│   ├── services/
│   │   └── doctor_service.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       ├── booking_sheet.dart
│       ├── doctor_card.dart
│       ├── empty_widget.dart
│       ├── error_widget.dart
│       ├── loading_widget.dart
│       ├── slot_card.dart
│       └── specialty_filter.dart
├── test/
│   ├── doctor_provider_test.dart
│   └── widget_test.dart
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

---

## Installation & Running Instructions

1. **Generate platform runner folders (if not already present in the workspace):**
   ```bash
   flutter create . --project-name bookmydoc --org com.bookmydoc
   ```
   > Run this without overwriting `lib/`, `test/`, `assets/`, `pubspec.yaml`, or `README.md` if prompted.

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run static analysis and tests:**
   ```bash
   flutter analyze
   flutter test
   ```

4. **Launch on an Android emulator or device:**
   ```bash
   flutter run
   ```

---

## Flutter & Dart Versions

- **Targeted Dart SDK:** `>=3.6.0 <4.0.0`
- **Targeted Flutter SDK:** Latest stable Flutter 3.x (3.27+ recommended for `CardThemeData` and `DialogThemeData`)
- **Note:** Exact installed `flutter --version` and `dart --version` output could not be queried automatically in the authoring environment because the shell executable was unavailable.

---

## State Management Explanation

State is managed centrally with **`Provider`** and **`ChangeNotifier`** in `lib/providers/doctor_provider.dart`:

- `BookMyDocApp` registers `DoctorProvider` at the root via `ChangeNotifierProvider` and immediately calls `loadDoctors()`.
- `DoctorProvider` holds:
  - The loaded doctor directory (`_doctors`)
  - Session-booked appointments (`_appointments`)
  - A `Set<String> _bookedSlotKeys` (`doctorId_date_time`) that preserves booked slot status even if the user refreshes or reloads mock data
  - Active `searchQuery` and `selectedSpecialty` filters, combined in `filteredDoctors`
  - `isLoading`, `isBooking`, `errorMessage`, `bookingErrorMessage`, and `themeMode`
- Screens subscribe with `context.watch<DoctorProvider>()` (or `context.select` for `themeMode`) so UI updates happen instantaneously—for example, disabling a booked slot on `DoctorDetailScreen` the moment a booking succeeds.
- Mutations triggered inside callbacks/forms use `context.read<DoctorProvider>()` to avoid unnecessary rebuilds.

---

## Mock API Explanation

`lib/services/doctor_service.dart` simulates a REST API using local JSON data (`assets/doctors.json`):

- **`fetchDoctors()`**: waits `1200ms` via `Future.delayed`, reads `assets/doctors.json` through `AssetBundle.loadString`, and parses records into typed `Doctor` and `Slot` models.
- **`submitBooking()`**: waits `1200ms` via `Future.delayed` to simulate a booking POST request.
- **Deterministic API Error Simulation**:
  - Open the home screen overflow menu (`⋮`) and select **Simulate API Error**.
  - This invokes `provider.simulateApiFailure()`, which passes `shouldFail: true` to `DoctorService.fetchDoctors()`.
  - The app deterministically renders `AppErrorWidget` with an actionable **Retry** button.
  - Tapping **Retry** calls `provider.loadDoctors()` and loads the doctors cleanly.
- `DoctorService` accepts optional `AssetBundle`, `fetchDelay`, and `bookingDelay` parameters so unit and widget tests run instantaneously and deterministically without timers.

---

## Assumptions

- Consultation fees are displayed in Indian Rupees (`₹`).
- Bookings are stored in memory for the current application session (no local database or backend persistence).
- Slot timestamps are stored in 24-hour `HH:mm` format and formatted to 12-hour `AM/PM` labels for readability.
- Date strings follow ISO `YYYY-MM-DD` format and are formatted via a lightweight built-in helper to avoid adding the `intl` package.
- Phone number validation strictly accepts 10 numeric digits (`^\d{10}$`).
- Each doctor's `(doctorId, date, time)` uniquely identifies a slot.

---

## Completed & Incomplete Features

### Completed
- All mandatory screens (Doctor List, Doctor Details, Booking Confirmation bottom sheet, Booking Success screen)
- Bonus **My Appointments** screen
- Simultaneous name search and specialty filtering
- Loading skeleton, empty, error/retry, and booking success UI states
- Deterministic API error simulation mechanism
- Duplicate booking and double-submission prevention
- Booking state preservation across navigation and reloads
- Light and dark theme toggle
- Responsive mobile and tablet layouts
- Unit and widget test suites covering all requested scenarios

### Incomplete / Not Included (by assessment scope)
- Persistent local storage (`SharedPreferences` / `SQLite`) across full app restarts
- Real backend API integration, user authentication, and push notifications
- Automated test execution report from this environment (see note below: shell tool was unavailable to invoke `flutter analyze` / `flutter test`)

---

## Future Improvements

- Persist booked appointments locally using `shared_preferences` or `drift`/`sqflite`
- Add appointment cancellation and rescheduling flows
- Add doctor ratings, clinic location, and bio details
- Add calendar date picker on the Doctor Details screen
- Support custom bundled `Inter` / `Poppins` font files in `assets/fonts/`
- Add integration tests for Android emulator verification

---

## Screenshots

> Add screenshots after running on an Android device or emulator:

| Doctor List | Doctor Details | Booking Sheet | Booking Success | My Appointments |
| :---: | :---: | :---: | :---: | :---: |
| *Screenshot placeholder* | *Screenshot placeholder* | *Screenshot placeholder* | *Screenshot placeholder* | *Screenshot placeholder* |
