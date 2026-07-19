# Mando — SalesRep App

![Flutter](https://img.shields.io/badge/Flutter-3.8%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.8-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)
![State management](https://img.shields.io/badge/state-Riverpod-6D4AFF)

A Flutter mobile app for field sales reps: manage customers, run store visits, place orders, collect payments, and track everything against a live balance/credit picture — all scoped to the rep's own book of business.

This app covers the **SalesRep** role only. Admin/Manager tooling (approvals, reporting, user management) lives in a separate dashboard and is out of scope here.

## Screenshots

| Dashboard | Customers | Customer Detail |
|---|---|---|
| ![Dashboard](docs/screenshots/dashboard.png) | ![Customers](docs/screenshots/customers.png) | ![Customer Detail](docs/screenshots/customer_detail.png) |

| Orders | Payments |
|---|---|
| ![Orders](docs/screenshots/orders.png) | ![Payments](docs/screenshots/payments.png) |

## Features

- **Auth** — login, persistent session, SalesRep-only role gate
- **Dashboard** — daily greeting, KPI cards (customers, in-progress visits, total sales, pending payments) with in-session trend indicators, and recent activity feeds
- **Customers** — search/browse, detail view, running balance, credit profile, statement, and financial ledger
- **Visits** — GPS-validated check-in, live visit timeline (orders/payments/photos), check-out with outcome & notes, cancel-in-progress
- **Orders** — create within an active visit, standalone order history, cancel with reason
- **Payments** — create within an active visit, standalone payment history (read-only status — approval is an Admin/Manager action)
- **Products** — searchable catalog with active/inactive filtering
- **Notifications** — payment-review outcomes (submitted/approved/rejected/reversed) with unread badge and deep links
- **Action history** — full audit trail (who/what/when, before → after diffs) for visits, orders, payments, customers, and products
- **Visit photos** — camera/gallery capture, thumbnail grid, full-screen pinch-zoom viewer

## Tech stack

- **Flutter** (Dart SDK ^3.8.1) with **Material 3**
- **Riverpod** for state management
- **go_router** for navigation
- **Dio** for networking, **flutter_secure_storage** for the auth token
- **Geolocator** for GPS visit check-in, **image_picker** for visit photos

## Project structure

Feature-first: each feature owns its data layer (API client + models) and presentation layer (screens + Riverpod providers).

```
lib/
├── core/                 # Cross-cutting: theme, router, networking, shared widgets
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── customers/
│   ├── visits/
│   ├── orders/
│   ├── payments/
│   ├── products/
│   ├── notifications/
│   └── shell/            # Bottom-nav app shell
│       └── <feature>/
│           ├── data/            # API client + models
│           └── presentation/
│               ├── providers/   # Riverpod providers
│               └── screens/
└── app.dart
```

## Getting started

### Prerequisites

- Flutter SDK (3.8+) and a configured Android/iOS toolchain
- A running instance of the Mando backend API (see the companion `Mando.Api` project; defaults to `http://localhost:8080` via Docker Compose)

### Run

```bash
flutter pub get
flutter run
```

By default the app points at `http://10.0.2.2:8080/api` on Android emulators (which resolves to the host machine) and `http://localhost:8080/api` elsewhere. To point at a different backend:

```bash
flutter run --dart-define=API_BASE_URL=https://your-host/api
```

### Tests & static analysis

```bash
flutter analyze
flutter test
```
