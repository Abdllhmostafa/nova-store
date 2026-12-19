<img width="387" height="867" alt="Screenshot 2026-12-19 214921" src="https://github.com/user-attachments/assets/b9593b66-8768-4c89-b9d3-d532bd710a9d" />
<img width="391" height="871" alt="Screenshot 2026-12-19 214930" src="https://github.com/user-attachments/assets/a3543c12-7e1c-4717-8bc3-acde4e05bd0b" />
<img width="387" height="867" alt="Screenshot 2026-12-19 214944" src="https://github.com/user-attachments/assets/4c0e27cf-0a61-40e7-b673-8439b07c0758" />
<img width="390" height="871" alt="Screenshot 2026-12-19 214957" src="https://github.com/user-attachments/assets/befb2f60-b408-405d-8e2d-35464f3ca612" />
<img width="387" height="870" alt="Screenshot 2026-12-19 215012" src="https://github.com/user-attachments/assets/810bee21-e9cd-4c89-9dec-e9a43de80d8b" />
<img width="390" height="870" alt="Screenshot 2026-12-19 215026" src="https://github.com/user-attachments/assets/9c99619b-72cd-487d-ae2b-60a7a5905a00" />
<img width="385" height="872" alt="Screenshot 2026-12-19 214909" src="https://github.com/user-attachments/assets/a829bc16-aedc-46e6-acf9-a6532d537d8a" />
<div align="center">

  <img src="assets/images/nova_logo_banner.png" alt="Nova Store Banner" width="100%" />

  <br/><br/>

  # 🛒 Nova Store

  **A modern, full-featured E-Commerce mobile application built with Flutter & Clean Architecture.**

  <p align="center">
    <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" /></a>
    <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart" /></a>
    <a href="https://bloclibrary.dev"><img src="https://img.shields.io/badge/State_Management-Bloc%2FCubit-blueviolet" alt="Bloc/Cubit" /></a>
    <a href="#"><img src="https://img.shields.io/badge/Architecture-Clean_Architecture-brightgreen" alt="Clean Architecture" /></a>
    <a href="#"><img src="https://img.shields.io/badge/Localization-EN%20%7C%20AR-orange" alt="Localization" /></a>
    <a href="https://github.com/Abdllhmostafa/nova-store"><img src="https://img.shields.io/github/repo-size/Abdllhmostafa/nova-store" alt="Repo Size" /></a>
  </p>

</div>

---

## 📖 Overview

**Nova Store** is a scalable, production-ready e-commerce mobile application crafted using Flutter. Designed following **Clean Architecture** principles and **SOLID** design patterns, the application delivers a seamless shopping experience with smooth state management powered by **BLoC/Cubit**, type-safe REST networking via **Retrofit & Dio**, and secure token management.

---

## ✨ Features

- 🔐 **Authentication & Security**:
  - Secure User Sign Up and Sign In.
  - JWT Token storage & persistent sessions via `flutter_secure_storage`.
  - Token interceptors for authorized API requests.

- 🛍️ **Product Catalog & Categories**:
  - Dynamic product browsing with category filtering.
  - Detailed product view (images, price, ratings, descriptions).

- 🔍 **Search & Discovery**:
  - Fast search functionality to find products by keyword.

- 🛒 **Shopping Cart**:
  - Add to cart, update quantity, and remove items.
  - Instant price calculation and cart total synchronization with backend.

- ❤️ **Wishlist**:
  - Save favorite products for later.
  - Synchronized state across product cards and wishlist screen.

- 👤 **User Profile**:
  - View profile information.
  - Edit profile credentials and update password securely.

- 🌐 **Multi-Language Support**:
  - English & Arabic localizations with dynamic switching.

- 📱 **Responsive UI**:
  - Scaled across various screen sizes using `flutter_screenutil`.

---

## 🏛️ Architecture & Project Structure

The project strictly follows **Clean Architecture** with feature-driven modular structure:

```
lib/
├── core/
│   ├── constants/        # Assets, strings, colors, dimensions
│   ├── di/               # GetIt & Injectable dependency injection setup
│   ├── error/            # Failures & custom exception handling
│   ├── helper/           # Secure storage & shared utilities
│   ├── localization/     # Localization delegates & cubit (AR / EN)
│   ├── network/          # Dio client, interceptors & network utilities
│   ├── routes/           # App route names & route generator
│   ├── services/         # Retrofit REST API interface definitions
│   └── usecase/          # Base use case abstraction
│
├── features/
│   ├── auth/             # Login & Register (Data, Domain, Presentation)
│   ├── cart/             # Shopping Cart (Data, Domain, Presentation)
│   ├── layout/           # Home, Categories, Navigation Layout
│   ├── profile/          # Profile view, edit & password update
│   ├── search/           # Product search feature
│   ├── splash/           # Splash & onboarding screens
│   └── wish_list/        # Favorite products & wishlist management
│
└── main.dart             # App entry point & dependency initialization
```

### 🧩 Layer Breakdown:
- **Presentation Layer**: UI screens, reusable widgets, and state controllers using `Bloc` / `Cubit`.
- **Domain Layer**: Enterprise business rules, abstract repository contracts, and `UseCase` implementations.
- **Data Layer**: Data Transfer Objects (DTOs), remote data sources using `Retrofit`, and repository implementations mapping network models to domain entities.

---

## 🛠️ Tech Stack & Packages

| Category | Technology / Package |
|---|---|
| **Framework** | [Flutter](https://flutter.dev) |
| **Language** | [Dart](https://dart.dev) |
| **State Management** | [flutter_bloc](https://pub.dev/packages/flutter_bloc) |
| **Dependency Injection** | [get_it](https://pub.dev/packages/get_it) & [injectable](https://pub.dev/packages/injectable) |
| **Networking & API** | [dio](https://pub.dev/packages/dio) & [retrofit](https://pub.dev/packages/retrofit) |
| **Serialization** | [json_serializable](https://pub.dev/packages/json_serializable) |
| **Functional Error Handling** | [dart_either](https://pub.dev/packages/dart_either) |
| **Secure Storage** | [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) |
| **Screen Responsiveness** | [flutter_screenutil](https://pub.dev/packages/flutter_screenutil) |
| **Code Generation** | [build_runner](https://pub.dev/packages/build_runner) |

---

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your machine:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.12.0)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio / Xcode / VS Code
- Git

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Abdllhmostafa/nova-store.git
   cd nova-store
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run code generation (Retrofit, Injectable, JsonSerializable):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## 🌐 Backend API

Nova Store communicates with the Route Misr E-Commerce REST API:
- **Base URL:** `https://ecommerce.routemisr.com/api/v1/`
- **Supported Endpoints:**
  - `POST /auth/signin` & `POST /auth/signup`
  - `GET /categories`
  - `GET /products`
  - `GET /cart`, `POST /cart`, `PUT /cart/{id}`, `DELETE /cart/{id}`, `DELETE /cart`
  - `GET /wishlist`, `POST /wishlist`, `DELETE /wishlist/{id}`
  - `PUT /users/updateMe/`, `PUT /users/changeMyPassword`

---

## 👨‍💻 Author

**Abdullah Mostafa**
- GitHub: [@Abdllhmostafa](https://github.com/Abdllhmostafa)

---

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).
