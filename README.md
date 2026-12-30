<div align="center">

  <img src="assets/images/nova_logo_banner.png" alt="Nova Store Banner" width="100%" />

  <br/><br/>

  # Nova Store

  A Flutter e-commerce app backed by Firebase Auth and Cloud Firestore.

  <p align="center">
    <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" /></a>
    <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart" /></a>
    <a href="https://bloclibrary.dev"><img src="https://img.shields.io/badge/State_Management-Bloc%2FCubit-blueviolet" alt="Bloc/Cubit" /></a>
    <a href="https://firebase.google.com"><img src="https://img.shields.io/badge/Backend-Firebase-FFCA28?logo=firebase&logoColor=black" alt="Firebase" /></a>
    <a href="#"><img src="https://img.shields.io/badge/Architecture-Clean_Architecture-brightgreen" alt="Clean Architecture" /></a>
  </p>

</div>

<img width="387" height="867" alt="Screenshot 2026-12-19 214921" src="https://github.com/user-attachments/assets/b9593b66-8768-4c89-b9d3-d532bd710a9d" />
<img width="391" height="871" alt="Screenshot 2026-12-19 214930" src="https://github.com/user-attachments/assets/a3543c12-7e1c-4717-8bc3-acde4e05bd0b" />
<img width="387" height="867" alt="Screenshot 2026-12-19 214944" src="https://github.com/user-attachments/assets/4c0e27cf-0a61-40e7-b673-8439b07c0758" />
<img width="390" height="871" alt="Screenshot 2026-12-19 214957" src="https://github.com/user-attachments/assets/befb2f60-b408-405d-8e2d-35464f3ca612" />
<img width="387" height="870" alt="Screenshot 2026-12-19 215012" src="https://github.com/user-attachments/assets/810bee21-e9cd-4c89-9dec-e9a43de80d8b" />
<img width="390" height="870" alt="Screenshot 2026-12-19 215026" src="https://github.com/user-attachments/assets/9c99619b-72cd-487d-ae2b-60a7a5905a00" />
<img width="385" height="872" alt="Screenshot 2026-12-19 214909" src="https://github.com/user-attachments/assets/a829bc16-aedc-46e6-acf9-a6532d537d8a" />

---

## Features

- **Splash:** Displays the centered logo with a bottom spinner while categories and products load, then runs a Hero transition into the home header.
- **Authentication:** Sign up, sign in, sign out, and password reset emails via Firebase Auth. Creates and reads a profile document under `users/{uid}`.
- **Catalogue:** Browse categories and products from Cloud Firestore. Filter products by category.
- **Product details:** View product images, price, description, size chips, and colour swatches. Each size/colour variant tracks its own stock.
- **Search:** Search loaded products on device.
- **Cart:** Add a variant to cart, update quantity, and remove items. Stored under `users/{uid}/cart` with one document per variant (`sku`). Checkout opens the single-screen cash-on-delivery checkout flow.
- **Checkout & Orders:** Submit delivery address and phone (cash on delivery only) through the `placeOrder` callable Cloud Function (`functions/index.js`). Prices, stock, and totals are verified inside a single Firestore transaction, with stale-price protection (`expectedTotal`) and idempotent retries (`requestId`). View past orders newest-first in the orders screen.
- **Wishlist:** Save and remove products under `users/{uid}/wishlist` with one document per product.
- **Profile:** View profile info, edit name, email (via Firebase email verification), and phone, and change password after re-authentication.
- **Theme:** Light and dark Material 3 themes following the system setting. Design tokens for colour, typography, spacing, and radius live in `lib/core/theme`.

---

## Tech Stack

| Category | Technology |
| --- | --- |
| Framework | Flutter (Material 3) |
| Language | Dart (`^3.12.2`) |
| Backend | Firebase Auth (`firebase_auth`), Cloud Firestore (`cloud_firestore`), Cloud Functions (`cloud_functions`, `functions/index.js`), `firebase_core` |
| State management | `flutter_bloc` (Bloc and Cubit) |
| Dependency injection | `get_it`, `injectable` |
| Error handling | `Either<Failure, T>` from `dart_either` |
| Responsive sizing | `flutter_screenutil` |
| Typography | IBM Plex Sans Arabic (bundled in `assets/fonts` as `NovaSans`) |
| Testing | `flutter_test`, `test`, `mocktail` |
| Code generation | `build_runner`, `injectable_generator` (DI registration only) |

---

## Project Structure

The app uses Clean Architecture with feature-first folders (`data`, `domain`, `presentation`).

```text
lib/
├── core/
│   ├── constants/        # Asset path constants
│   ├── di/               # get_it and injectable configuration
│   ├── error/            # Failure types and error handling
│   ├── helper/           # Shared helper utilities
│   ├── routes/           # Route names and route generator
│   ├── theme/            # Colour, typography, spacing, radius tokens and theme widgets
│   ├── utils/            # Price formatting utilities
│   └── widgets/          # Shared widgets (NovaLogo)
├── features/
│   ├── auth/             # Sign in, sign up, logout, password reset
│   ├── cart/             # Cart CRUD backed by users/{uid}/cart
│   ├── layout/           # Home, categories, products, product details
│   ├── orders/           # Checkout flow, order confirmation, and order history
│   ├── profile/          # View profile, edit profile, change password
│   ├── search/           # Product search
│   ├── splash/           # Launch screen and Hero transition
│   └── wish_list/        # Wishlist backed by users/{uid}/wishlist
├── firebase_options.dart # Generated FlutterFire config
└── main.dart             # App entry point and Firebase initialization
```

Other top-level items:

- `firestore.rules` — Cloud Firestore security rules.
- `firestore.indexes.json` — Composite Firestore indexes.
- `functions/` — Callable Cloud Functions (`placeOrder`) and unit tests.
- `nova_catalog/` — Sample catalogue data (`catalog.json`, `catalog.csv`, `categories.csv`) and `seed.mjs` to populate Firestore.
- `rules-tests/` — Firestore emulator security-rules test suite synced from `firestore.rules`.
- `test/` — 57 tests across 12 files using `mocktail`.

---

## Data Model

- `categories/{id}` — Product categories.
- `products/{id}` — Products with size and colour variants. Each variant carries its own `sku`, `size`, `color`, `colorHex`, and `stock`.
- `users/{uid}` — User profile document (`name`, `email`, `phone`, `role`).
- `users/{uid}/cart/{sku}` — Cart items, one document per variant.
- `users/{uid}/wishlist/{productId}` — Wishlist items, one document per product.
- `orders/{orderId}` — Created exclusively by the `placeOrder` Cloud Function (`userId`, `items`, `total`, `status`, `paymentMethod`, `deliveryAddress`, `phone`, `createdAt`).

---

## How to Run

### Prerequisites

- Flutter SDK (matching Dart `^3.12.2`)
- Android Studio, Xcode, or VS Code
- A configured Firebase project (the repo includes `firebase_options.dart` and `android/app/google-services.json` for project `nova-b9bcf`)

### Steps

1. Clone the repository:
   ```bash
   git clone https://github.com/Abdllhmostafa/nova-store.git
   cd nova-store
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

If you change any `@injectable` / `@LazySingleton` annotations, regenerate DI config:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Pointing to Your Own Firebase Project

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Email/Password** under Authentication > Sign-in method.
3. Create a **Cloud Firestore** database.
4. Install the Firebase CLI and FlutterFire CLI, then run:
   ```bash
   flutterfire configure
   ```
   This regenerates `lib/firebase_options.dart` and the platform config files (such as `android/app/google-services.json`).
5. Deploy the security rules and indexes:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```
6. Seed the catalogue using `nova_catalog/seed.mjs` (keep the service account key outside the repository):
   ```bash
   export GOOGLE_APPLICATION_CREDENTIALS="$HOME/keys/nova-service-account.json"
   cd nova_catalog
   npm install
   node seed.mjs
   ```

---

## Running Against the Firestore Emulator

1. Install the Firebase CLI (`firebase-tools`) if not already installed.
2. Start the Firestore emulator:
   ```bash
   firebase emulators:start --only firestore
   ```
3. Seed sample data into the emulator (no service account key required):
   ```bash
   export FIRESTORE_EMULATOR_HOST=localhost:8080
   cd nova_catalog
   npm install
   node seed.mjs
   ```
4. To connect the Flutter app itself to the local emulator, call `FirebaseFirestore.instance.useFirestoreEmulator('<host>', 8080)` after `Firebase.initializeApp(...)` in `lib/main.dart` (use `10.0.2.2` on the Android emulator or `localhost` on iOS simulator/desktop). The app does not toggle this automatically.

---

## Running Tests

The repository has 57 tests across 12 files using `mocktail`.

```bash
flutter test
```

---

## Security Rules Model

Rules are defined in `firestore.rules`:

- **Catalogue (`categories`, `products`):** Public read-only (`allow read: if true; allow write: if false;`). Writes are done via Admin SDK (`nova_catalog/seed.mjs`) only.
- **Users (`users/{uid}`):** Readable and writable only when `request.auth.uid == uid`. Deletes are denied. Users cannot assign or escalate `role` beyond `'user'` on create, and cannot change `role` on update.
- **Cart (`users/{uid}/cart/{sku}`):** Readable and writable only by that `uid`.
- **Wishlist (`users/{uid}/wishlist/{productId}`):** Readable and writable only by that `uid`.
- **Orders (`orders/{orderId}`):** Readable only when `userId == request.auth.uid`. Client writes are completely denied (`allow write: if false;`); orders are created only by the `placeOrder` Cloud Function via the Admin SDK.

---

## Author

**Abdullah Mostafa** — [@Abdllhmostafa](https://github.com/Abdllhmostafa)
