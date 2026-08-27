# 🏢 Akeray - Property & Asset Management (Owners Portal)

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![State](https://img.shields.io/badge/State-Provider-blue?style=for-the-badge)
![API](https://img.shields.io/badge/Networking-Dio-0052CC?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platforms-iOS%20|%20Android%20|%20Web-4EAA25?style=for-the-badge)

**Akeray Owners Portal** is a cross-platform mobile and web application engineered for commercial and residential property owners. Built with Flutter and modern clean architecture, it provides property owners with real-time visibility, financial analytics, lease management, parking control, tenant operations, and communication tools.

---

## 🌟 Key Features & Modules

### 1. 📊 Financial Overview & Analytics
- **Hero Portfolio Card**: Owner account status, active phone, and monthly revenue overview.
- **Interactive Metric Cards**: Real-time totals for Properties, Occupied/Vacant Units, Active Leases, Pending Payments, and Active Requests.
- **Interactive Financial Date Picker**: Calculate and compare expected vs. collected lease payments over custom date ranges.
- **Monthly Revenue & Occupancy Trends**: Interactive visual charts and quick action shortcuts.

### 2. 🏢 Property & Unit Inventory
- Multi-property listings with total units, floors, and occupancy rates.
- Add new properties with full address, property types, and geo-locations.
- Manage individual units, unit types (Commercial, Residential, Office, Retail), and floor designations.

### 3. 👥 Tenant Management
- Filtered tenant roster with phone numbers, emails, active property, and assigned units.
- Interactive tenant status toggling (Active / Blocked / Archived).
- Register new tenants with identification documents and emergency contact records.

### 4. 📄 Lease Management & Adjustments
- Dynamic lease tracking with payment frequencies (Monthly, Quarterly, Semiannually, Annually).
- **New Lease Creation**: Collapsible lease terms, internal start/end dates, grace periods, deposit schemes, and discount rules.
- **Rent Increase**: Configurable amount / percentage increases with tenant notification automation.
- **Management Fee Increase**: Schedule unit-specific or property-wide management fee revisions.
- **Send Utility Fee Reminders**: Interactive multi-month selector chips sending batch reminders via SMS/Notification.
- **Excel Export**: Export lease data into `.xlsx` spreadsheets.

### 5. 💳 Payments & Billings
- Complete payment ledger tracking Pending, Successful, and Rejected payments.
- **Owner Billings**: Track manual and automated bills with owner allocations.
- **In-App Document Viewer**: Interactive viewer with zoom & pan (`InteractiveViewer`) to preview and open MinIO payment proof PDFs and receipt images in full resolution.

### 6. 🏷️ Sales Pipeline
- Record property sales with buyer details, phone numbers, units, amounts, and dates.
- Search, filter, and archive sales records.

### 7. 🅿️ Parking Lots & Parking Activities
- **Parking Lots**: Manage basement and surface parking facilities with total and available slots.
- **Parking Activities**: Track vehicle entry/exit times, license plates, contact numbers, and parking fees.

### 8. 🔧 Maintenance & Requests
- View tenant requests with type restrictions (**Maintenance** and **Rent Amount**).
- Submit new requests with photo attachments and priority levels.

### 9. 🔔 Notifications & Broadcasts
- Direct notification center scoped strictly to the authenticated owner.
- **Broadcast Composer**: Multi-channel delivery (**Both**, **Notification**, **SMS**) targetable by property and unit types.

### 10. 👤 Profile & User Management
- Manage staff, property managers, and administrative sub-users with role-based access.
- Update profile details and change authentication credentials securely.

---

## 🏗️ Architecture & Project Structure

The project follows a **Feature-First Clean Architecture**:

```
lib/
├── core/
│   ├── api/          # ApiClient (Dio), Interceptors, Endpoints
│   ├── theme/        # Dark & Light Color Palettes, Typography
│   ├── utils/        # Formatters, Cross-Platform File Saver
│   └── widgets/      # GlassCard, StatusBadge, MetricCard
│
├── features/
│   ├── auth/                 # Authentication, Splash, Login
│   ├── billings/             # Owner Billings & Proof Viewer
│   ├── dashboard/            # Overview, Stats, Navigation
│   ├── leases/               # Leases, Rent & Fee Increases
│   ├── notifications/        # Personal Notifications & SMS
│   ├── parking_activities/   # Vehicle Entry/Exit Ledger
│   ├── parking_lots/         # Parking Lot Capacity Management
│   ├── payments/             # Transactions & Date Range Filters
│   ├── properties/           # Properties & Unit Hierarchy
│   ├── requests/             # Maintenance & Support Tickets
│   ├── sales/                # Real Estate Sales Management
│   ├── settings/             # Owner Profile & Password Reset
│   ├── tenants/              # Tenant Roster & Verification
│   └── users/                # Team & Role-Based Access
│
└── main.dart                 # MultiProvider & App Entrypoint
```

---

## 🚀 Getting Started

### Prerequisites
- **Flutter SDK**: `>= 3.12.0`
- **Dart SDK**: `>= 3.0.0`
- **Xcode** (for iOS Simulator / iOS devices)
- **Android Studio / Android SDK** (for Android Emulator / Android devices)
- **Google Chrome** (for Web preview)

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/Mekdi-kassa/Akeray-Owner.git
   cd Akeray-Owner
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify analyzer**:
   ```bash
   flutter analyze
   ```

---

## 📱 Running the Application

### Running on iOS Simulator
```bash
# Launch iOS Simulator
open -a Simulator

# Run application
flutter run -d apple_ios_simulator
```

### Running on Android Emulator
```bash
# List available emulators
flutter emulators

# Launch Android emulator (e.g. Pixel_6)
flutter emulators --launch Pixel_6

# Run application
flutter run -d Pixel_6
```

### Running on Chrome (Web)
```bash
flutter run -d chrome --web-port=8080
```

---

## 🔐 API & Environment

- **Production API**: `https://akerayapi.betechplc.com/api`
- **Staging API**: `https://staging-akeray-api.betechplc.com/api`
- **Authentication**: JWT Bearer Token stored securely with `flutter_secure_storage` and auto-injected on all requests via `ApiClient` interceptors.

---

## 📄 License
Copyright © 2026 Akeray Property Management. All rights reserved.
