<div align="center">

  <img src="assets/images/nova_icon_512.png" alt="Nova Store Logo" width="120" />

  # Nova Store

  **A modern fashion E-Commerce mobile application built with Flutter, Clean Architecture, and Firebase.**

  <p align="center">
    <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" /></a>
    <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart" /></a>
    <a href="https://firebase.google.com"><img src="https://img.shields.io/badge/Backend-Firebase-FFCA28?logo=firebase&logoColor=black" alt="Firebase" /></a>
    <a href="https://bloclibrary.dev"><img src="https://img.shields.io/badge/State_Management-Bloc%2FCubit-blueviolet" alt="Bloc/Cubit" /></a>
    <a href="#"><img src="https://img.shields.io/badge/Architecture-Clean_Architecture-brightgreen" alt="Clean Architecture" /></a>
    <a href="https://github.com/Abdllhmostafa/nova-store"><img src="https://img.shields.io/github/repo-size/Abdllhmostafa/nova-store" alt="Repo Size" /></a>
  </p>

</div>

---

## 📖 Overview

**Nova Store** is a clothing e-commerce mobile application crafted with **Flutter** following **Clean Architecture** and **Feature-First** principles. It uses **Firebase Authentication** and **Cloud Firestore** as its backend, **BLoC/Cubit** for state management, **GetIt + Injectable** for dependency injection, and a custom editorial black-and-white design system (`NovaSans` / IBM Plex Sans Arabic) supporting both **Light** and **Dark** modes.

---

## 📸 Screenshots

<div align="center">

| Home | Product Details | Navigation Drawer | Wishlist |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home.jpg" alt="Home Screen" width="200" /> | <img src="docs/screenshots/product_details.jpg" alt="Product Details Screen" width="200" /> | <img src="docs/screenshots/drawer.png" alt="Navigation Drawer" width="200" /> | <img src="docs/screenshots/wishlist.png" alt="Wishlist Screen" width="200" /> |

| My Bag | Sign In | Create Account |
| :---: | :---: | :---: |
| <img src="docs/screenshots/bag.png" alt="My Bag Screen" width="200" /> | <img src="docs/screenshots/login.png" alt="Sign In Screen" width="200" /> | <img src="docs/screenshots/register.png" alt="Create Account Screen" width="200" /> |

</div>

---

## ✨ Features

- 🚀 **Seamless Splash Transition**:
  - White native launch handoff leading directly into a centered wordmark splash that flies into the Home app bar via a `Hero` (`nova_wordmark`) transition.

- 🔐 **Firebase Authentication**:
  - Email/Password Sign In, Register, Sign Out, and Forgot Password reset link.
  - Persistent session synced in real time via `authStateChanges()`.
  - Automatic reset of in-memory bag & wishlist when signing out.

- 🛍️ **Clothing Catalog & Variants**:
  - 5 categories (`Shirts`, `T-Shirts`, `Trousers`, `Outerwear`, `Dresses`) and 50 seeded products with 396 size/color variants.
  - Dynamic **size chips** (`XS–XL` or waist sizes `30–36` for trousers) and **color swatches** with per-variant stock validation (`Only X left` / `Out of stock`).
  - Integer-piaster pricing formatted cleanly via `PriceFormatter`, with struck-through original prices and discount badges.

- 🔍 **Bilingual Search**:
  - Instant search across English & Arabic titles, categories, colors, and `searchKeywords`.

- 🛍️ **Shopping Bag (Cart)**:
  - Per-SKU bag stored under `users/{uid}/cart/{sku}` in Cloud Firestore.
  - Stock-checked add-to-bag, quantity updates, item removal, clear bag, and real-time total calculation.

- ❤️ **Wishlist**:
  - Per-user favorites stored under `users/{uid}/wishlist/{productId}`, synchronized across product cards, details, and wishlist screen.

- 👤 **User Profile**:
  - View and edit personal info (`name`, `phone`, `email` with `verifyBeforeUpdateEmail`).
  - Secure password update with `reauthenticateWithCredential`.

- 🎨 **Design System (`lib/core/theme/`)**:
  - High-contrast monochrome storefront theme with a single blue accent (`#0066B2`), sale red (`#EF3340`), and **Light & Dark** mode support.
  - Bundled `IBM Plex Sans Arabic` (`NovaSans`) font family (weights 400–700).

---

## 🏛️ Architecture & Project Structure

```text
lib/
├── core/
│   ├── constants/        # Asset paths
│   ├── di/               # GetIt & Injectable DI setup (FirebaseAuth, FirebaseFirestore)
│   ├── error/            # Failures & Firebase error mapping
│   ├── helper/           # FlutterSecureStorage helper
│   ├── localization/     # Reserved localization maps (EN / AR)
│   ├── routes/           # App route names & route generator
│   ├── theme/            # Colors, typography, spacing, radius, light/dark ThemeData & widgets
│   └── utils/            # PriceFormatter (piasters -> EGP)
│
├── features/
│   ├── auth/             # Login, Register, Logout, Forgot Password
│   ├── cart/             # SKU-based shopping bag (Firestore)
│   ├── layout/           # Home, Categories, Products grid, Product details (variants)
│   ├── profile/          # Profile view, edit & change password
│   ├── search/           # Local English/Arabic product search
│   ├── splash/           # White splash with nova_wordmark Hero transition
│   └── wish_list/        # Per-user favorites (Firestore)
│
├── firebase_options.dart # Generated by FlutterFire CLI
└── main.dart             # App entry point, Firebase initialization & DI wiring

nova_catalog/             # Catalog JSON/CSV + Node.js Firestore seeding script (seed.mjs)
firestore.rules           # Cloud Firestore security rules
firestore.indexes.json    # Optional composite indexes for server-side filtering
```

---

## 🛠️ Tech Stack & Packages

| Category | Technology / Package |
|---|---|
| **Framework** | [Flutter](https://flutter.dev) |
| **Language** | [Dart](https://dart.dev) |
| **Backend & Auth** | [firebase_core](https://pub.dev/packages/firebase_core), [firebase_auth](https://pub.dev/packages/firebase_auth), [cloud_firestore](https://pub.dev/packages/cloud_firestore) |
| **State Management** | [flutter_bloc](https://pub.dev/packages/flutter_bloc) |
| **Dependency Injection** | [get_it](https://pub.dev/packages/get_it) & [injectable](https://pub.dev/packages/injectable) |
| **Functional Error Handling** | [dart_either](https://pub.dev/packages/dart_either) |
| **Local Storage** | [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) |
| **Screen Responsiveness** | [flutter_screenutil](https://pub.dev/packages/flutter_screenutil) |
| **Testing** | `flutter_test` & [mocktail](https://pub.dev/packages/mocktail) |
| **Code Generation** | [build_runner](https://pub.dev/packages/build_runner) |

---

## 🔥 Firestore Data Model

```text
categories/{categoryId}            # name, nameAr, imageUrl, order, isActive
products/{productId}               # title, titleAr, price (piasters), oldPrice, variants[], sizes[], colors[], ...
users/{uid}                        # name, email, phone, role ("user"), createdAt, updatedAt
  ├── cart/{sku}                   # productId, sku, size, color, colorHex, unitPrice, quantity
  └── wishlist/{productId}         # productId, addedAt
orders/{orderId}                   # Reserved in security rules for upcoming Checkout feature
```

Security rules live in [`firestore.rules`](firestore.rules) — catalog collections are read-only for clients and managed exclusively through the Admin SDK seeding script.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.12.0)
- Node.js (for seeding Firestore via `nova_catalog/seed.mjs`)
- A Firebase project with **Authentication (Email/Password)** and **Cloud Firestore** enabled

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Abdllhmostafa/nova-store.git
   cd nova-store
   ```

2. **Install dependencies & generate DI config:**
   ```bash
   flutter pub get
   dart run build_runner build
   ```

3. **Configure Firebase:**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<your-firebase-project-id>
   ```

4. **Publish Firestore Security Rules:**
   Copy the contents of [`firestore.rules`](firestore.rules) into **Firebase Console → Firestore Database → Rules** and click **Publish**.

5. **Seed the Catalog (optional):**
   Download a service account key **outside** the repository, then run inside `nova_catalog/`:
   ```powershell
   cd nova_catalog
   npm install
   $env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\outside\repo\nova-service-account.json"
   node seed.mjs
   ```

6. **Run the app & tests:**
   ```bash
   flutter test
   flutter run
   ```

---

## 👨‍💻 Author

**Abdullah Mostafa**
- GitHub: [@Abdllhmostafa](https://github.com/Abdllhmostafa)

---

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).
