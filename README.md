# AutoCare

<div align="center">

**A modern, offline-first service centre management app built with Flutter and SQLite.**

Manage vehicles, bookings, billing, employees, service history, and spare-part discovery from one polished mobile workspace.

![Flutter](https://img.shields.io/badge/Flutter-Mobile-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12.2-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Local%20Database-003B57?logo=sqlite&logoColor=white)
![License](https://img.shields.io/badge/License-Private-lightgrey)

</div>

## Overview

AutoCare is a multi-user automobile service centre application for Android, iOS, web, Windows, macOS, and Linux. It uses organization-scoped data so every vehicle, booking, bill, employee, and activity record stays isolated within the registered service centre.

The interface follows a calm lime-and-cream design system with reusable widgets, compact information panels, rounded controls, and light Material 3 theming.

## Features

### Organization and authentication
- Organization registration and founder account setup
- Secure password hashing
- Employee accounts and role-based permissions
- Persistent login session with safe logout and restart behavior
- Organization-wide employee and access management

### Vehicle management
- Register customer vehicles
- Track owner, contact, registration, brand, model, type, and fuel type
- Search and filter vehicle records
- Edit and remove vehicles with permission checks

### Service operations
- Create service bookings for registered vehicles
- Select services from a structured service catalogue
- Calculate discounts and GST
- Track service status from pending to completed
- Record spare-parts charges and billing totals

### Dashboard and history
- Live SQLite-derived operational metrics
- Revenue, vehicle, booking, pending, and completion summaries
- Refreshable dashboard and quick actions
- Billing and pending-work screens
- Complete service history with detailed booking information

### Catalogue and settings
- Vehicle product catalogue powered by the DummyJSON REST API
- Lime, cream, and dark application themes
- Configurable service centre profile and administrator name
- Traceable organization activity history

## Screens

| Screen | Purpose |
|---|---|
| Dashboard | Live metrics and quick navigation |
| Vehicles | Search, register, and manage customer vehicles |
| Service Booking | Select a vehicle, services, and booking dates |
| Service History | Review pending, completed, paid, and billed work |
| Product Catalogue | Browse vehicle products from the remote catalogue |
| Settings | Themes, profile, employees, and permissions |

## Technology Stack

- **Flutter** - Cross-platform application UI
- **Dart** - Application logic
- **SQLite / sqflite** - Local persistent storage
- **sqflite_common_ffi** - SQLite support for desktop and tests
- **Shared Preferences** - Settings and session preferences
- **HTTP** - Remote product catalogue requests
- **Crypto** - Password hashing support
- **Flutter Test** - Widget and business-logic coverage

## Project Structure

```text
app/
|-- lib/
|   |-- core/
|   |   |-- database/
|   |   `-- utils/
|   |-- features/
|   |   |-- activity/
|   |   |-- auth/
|   |   |-- catalogue/
|   |   |-- dashboard/
|   |   |-- service_booking/
|   |   |-- service_history/
|   |   |-- settings/
|   |   `-- vehicles/
|   |-- shared/widgets/
|   |-- theme/
|   |-- app.dart
|   `-- main.dart
`-- test/
```

Each feature follows a data-oriented structure:

```text
features/<feature>/
|-- data/
|-- models/
|-- services/
|-- widgets/
|-- layouts/
`-- screens/
```

## Getting Started

### Prerequisites

- Flutter SDK compatible with Dart `^3.12.2`
- A configured device, emulator, simulator, or desktop target
- Git

Verify your environment:

```powershell
flutter doctor
flutter --version
```

### Installation

```powershell
git clone <your-repository-url>
cd AutoCare/app
flutter pub get
flutter run
```

### Run on a specific platform

```powershell
flutter run -d windows
flutter run -d chrome
flutter run -d android
```

## Testing

Run the complete test suite:

```powershell
cd app
flutter test
```

Run static analysis:

```powershell
cd app
flutter analyze
```

The current test coverage includes billing calculations, organization isolation, authentication, permissions, vehicle and booking workflows, service status changes, dashboard metrics, catalogue parsing, and the primary widget navigation flow.

## Data and Catalogue

AutoCare stores application data locally with SQLite. Database initialization and feature repositories are organized under `app/lib/core/database/` and the feature `data/` folders.

The product catalogue is fetched from:

```text
https://dummyjson.com/products/category/vehicle
```

An internet connection is required for catalogue results. Core organization, vehicle, booking, history, and settings workflows remain local.

## Design System

The visual system is centralized in `app/lib/theme/`:

- Lime and cream palettes
- Near-black text
- Rounded cards and actions
- Shared spacing, typography, radius, dimensions, and shadows
- Reusable widgets under `app/lib/shared/widgets/`

See [degine.md](app/degine.md) for the complete UI specification.

## Build

```powershell
cd app
flutter build apk
flutter build web
flutter build windows
```

## License

This repository is private. Add a license before distributing the project publicly.
