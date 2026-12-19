# Flip — a Flutter shopping app (course project)

A copy of the Flip.kz shopping app, built for a Flutter course. The final version lives in `lab4/lib/lab9/`.

## Features

- Sign in and registration
- Product catalog from a REST API: list or grid view, pull-to-refresh, swipe to remove with undo
- Loading and error screens with a retry button
- Product page with a photo carousel and a Hero animation
- Search by title and category with debounce
- Cart and favorites
- Checkout, order history and package statuses (delivery is simulated by time)
- Loyalty discount of 3–7% and a personal account
- Russian and English on the main screens
- Profile: avatar, name, notes, dark theme
- Photo diary with geotags and a delivery point picked by GPS

## Tech stack

| Task | Solution |
|---|---|
| State management | `flutter_bloc` |
| Networking | `http`, [Fake Store API](https://fakestoreapi.com) |
| Local storage | SQLite (`sqflite`), `shared_preferences`, app files |
| Camera and gallery | `image_picker`, `permission_handler` |
| Geolocation | `geolocator` |

## Project structure

```
lab4/lib/lab9/
├── main13.dart   # entry point
├── blocs/        # state
├── data/         # API and local storage
├── models/
├── screens/
├── services/     # camera, geolocation
└── widgets/
```

The other folders in `lab4/lib/` are earlier lab and homework assignments.

## Running the app

Requires Flutter with Dart 3.13.2 or newer.

```bash
cd lab4
flutter pub get
flutter run -t lib/lab9/main13.dart
```

Tests:

```bash
flutter test
```

Test account: `student@narxoz.kz` / `123456`.

## Data storage

There is no backend: all user data is stored on the device.

The cart, favorites and orders are kept in a local SQLite database, `flip.db` (tables `cart`, `favorites` and `orders`). Accounts, settings, notes, the photo diary and the delivery point are kept in `shared_preferences`. Passwords of registered users are stored as a salted SHA-256 hash.
