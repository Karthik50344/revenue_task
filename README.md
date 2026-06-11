# Task Revenue App - Project Structure

## Overview
Production-ready Flutter app with task-based revenue sharing system.

## Architecture: MVVM + BLoC Pattern

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # Root app widget with providers
│
├── core/                              # Core utilities & shared code
│   ├── config/
│   │   ├── app_config.dart           # App configuration
│   │   ├── firebase_config.dart      # Firebase setup
│   │   └── ad_config.dart            # Ad configuration
│   ├── constants/
│   │   ├── app_constants.dart        # App-wide constants
│   │   ├── api_constants.dart        # API endpoints
│   │   └── asset_constants.dart      # Asset paths
│   ├── theme/
│   │   ├── app_theme.dart            # Theme data
│   │   ├── app_colors.dart           # Color palette
│   │   └── app_text_styles.dart      # Text styles
│   ├── utils/
│   │   ├── validators.dart           # Form validators
│   │   ├── logger.dart               # Logging utility
│   │   ├── date_formatter.dart       # Date formatting
│   │   └── responsive.dart           # Responsive helpers
│   ├── errors/
│   │   ├── exceptions.dart           # Custom exceptions
│   │   └── failures.dart             # Failure classes
│   └── network/
│       ├── network_info.dart         # Internet connectivity
│       └── api_client.dart           # HTTP client wrapper
│
├── data/                              # Data layer
│   ├── models/                        # Data models
│   │   ├── user_model.dart
│   │   ├── wallet_model.dart
│   │   ├── task_model.dart
│   │   └── transaction_model.dart
│   ├── repositories/                  # Repository implementations
│   │   ├── auth_repository.dart
│   │   ├── user_repository.dart
│   │   ├── wallet_repository.dart
│   │   ├── task_repository.dart
│   │   └── ad_repository.dart
│   └── datasources/                   # Data sources
│       ├── remote/
│       │   ├── firebase_auth_datasource.dart
│       │   ├── firestore_datasource.dart
│       │   └── remote_config_datasource.dart
│       └── local/
│           ├── secure_storage_datasource.dart
│           └── shared_prefs_datasource.dart
│
├── domain/                            # Business logic layer
│   ├── entities/                      # Domain entities
│   │   ├── user_entity.dart
│   │   ├── wallet_entity.dart
│   │   └── task_entity.dart
│   └── usecases/                      # Use cases
│       ├── auth/
│       ├── wallet/
│       └── tasks/
│
├── presentation/                      # Presentation layer
│   ├── bloc/                          # BLoC state management
│   │   ├── auth/
│   │   ├── wallet/
│   │   ├── tasks/
│   │   └── app/
│   ├── screens/                       # App screens
│   │   ├── splash/
│   │   ├── onboarding/
│   │   ├── auth/
│   │   ├── home/
│   │   ├── wallet/
│   │   └── tasks/
│   ├── widgets/                       # Reusable widgets
│   │   ├── common/
│   │   ├── buttons/
│   │   ├── cards/
│   │   └── dialogs/
│   └── routes/
│       └── app_router.dart            # GoRouter configuration
│
└── services/                          # App services
    ├── ad_service.dart                # Ad management
    ├── analytics_service.dart         # Analytics
    └── notification_service.dart      # Push notifications
```

## Development Phases

### Phase 1: Main App Structure ✓
- Project setup
- Dependencies configuration
- Core utilities
- Theme & constants

### Phase 2: Authentication
- Firebase auth setup
- Login/Register UI
- Google Sign-In
- Session management
- Terms & Conditions

### Phase 3: Home Screen
- Dashboard UI
- User stats
- Navigation
- Internet validation

### Phase 4: Wallet System
- Wallet UI
- Balance display
- Withdraw functionality
- Transaction history

### Phase 5: Tasks & Ads
- Task list
- Task completion
- Ad integration
- Points allocation
- Revenue distribution

## Key Features
- ✅ Offline-first with connectivity checks
- ✅ Secure authentication with session persistence
- ✅ Responsive UI (Mobile, Tablet, Web)
- ✅ Production-ready error handling
- ✅ Clean architecture (MVVM + BLoC)
- ✅ Firebase backend integration
- ✅ AdMob integration
- ✅ Legal compliance (T&C)