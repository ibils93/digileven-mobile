# Digileven Mobile App

Aplikasi mobile untuk Sistem Informasi Manajemen Madrasah Digileven.

## Tech Stack

- **Framework:** Flutter
- **State Management:** Riverpod
- **Navigation:** GoRouter
- **HTTP Client:** Dio
- **Local Storage:** Hive
- **QR Scanner:** mobile_scanner
- **Text-to-Speech:** flutter_tts
- **Icons:** Lucide Icons

## Getting Started

### Prerequisites

- Flutter SDK (>=3.2.0)
- Android Studio / VS Code
- Android SDK / Xcode

### Installation

1. Install Flutter SDK
2. Clone repository
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

### Configuration

Set the API base URL via environment variable:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api-url.com
```

Or for release build:

```bash
flutter build apk --dart-define=API_BASE_URL=https://your-api-url.com
```

## Project Structure

```
lib/
├── main.dart                    # Entry point
├── app/                         # App configuration
│   ├── app.dart                 # MaterialApp setup
│   └── routes.dart              # GoRouter routes
├── core/                        # Core utilities
│   ├── constants/               # Constants (API endpoints, strings)
│   ├── network/                 # HTTP client (Dio)
│   ├── storage/                 # Local storage (Hive)
│   ├── auth/                    # Auth service
│   ├── theme/                   # App theme
│   └── utils/                   # Utilities
├── features/                    # Feature modules
│   ├── auth/                    # Authentication
│   ├── home/                    # Home screen
│   ├── kiosk/                   # Kiosk Presensi
│   ├── attendance/              # Presensi Kelas
│   ├── journal/                 # Jurnal Mengajar
│   ├── kinerja/                 # Jurnal Kinerja
│   ├── assessment/              # Asesmen & Capaian
│   ├── piket/                   # Piket Harian
│   ├── monitoring/              # Monitoring
│   ├── notification/            # Notifikasi
│   └── escalation/              # Eskalasi
└── shared/                      # Shared widgets
    ├── widgets/                 # Reusable widgets
    └── providers/               # Shared providers
```

## Features

### Phase 1: Setup (Done)
- [x] Project structure
- [x] Theme (colors matching web app)
- [x] Navigation (GoRouter with role-based tabs)
- [x] HTTP client (Dio)
- [x] Local storage (Hive)
- [x] Auth service

### Phase 2: Auth & Core (In Progress)
- [ ] Login screen
- [ ] User context
- [ ] Role-based navigation
- [ ] Home screen

### Phase 3: Kiosk Presensi
- [ ] QR scanner
- [ ] Manual NISN input
- [ ] Voice announcement
- [ ] Stats panel
- [ ] Scan history

### Phase 4: Presensi Kelas + Jurnal + Kinerja
- [ ] Presensi Kelas
- [ ] Jurnal Mengajar
- [ ] Jurnal Kinerja
- [ ] Asesmen & Capaian
- [ ] Offline sync

### Phase 5: Piket Harian
- [ ] Piket dashboard
- [ ] Patrol log
- [ ] Izin keluar
- [ ] Laporan insiden

### Phase 6: Monitoring + Eskalasi
- [ ] Monitoring Murid
- [ ] Monitoring (Wali Kelas)
- [ ] Eskalasi
- [ ] Push notifications

### Phase 7: Polish + Testing
- [ ] Offline fallback
- [ ] Biometric login
- [ ] App icons, splash screen
- [ ] Testing

## API Endpoints

All endpoints connect to the existing Digileven web API:

- Auth: `/api/auth/login`, `/api/auth/me`, `/api/auth/logout`
- Kiosk: `/api/v1/kiosk/config`, `/api/v1/kiosk/scan/resolve`, `/api/v1/kiosk/scan`
- Presensi: `/api/v1/guru/absensi-kelas`
- Jurnal: `/api/v1/guru/jurnal`
- Kinerja: `/api/v1/guru/kinerja`
- Asesmen: `/api/v1/guru/assessments`, `/api/v1/guru/scores`
- Piket: `/api/v1/piket/overview`, `/api/v1/piket/patrol`, `/api/v1/piket/leave-permits`

## License

Proprietary - Digileven
