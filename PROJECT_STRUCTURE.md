# Restaurant Mobile App - Project Structure

## Overview
This Flutter application follows the Riverpod + Repository Pattern architecture for a restaurant management system.

## Folder Structure

```
lib/
├── core/                           # Core functionality
│   ├── constants/                  # App-wide constants
│   │   ├── app_colors.dart        # Color palette
│   │   ├── app_routes.dart        # Route definitions
│   │   └── app_strings.dart       # String constants (Spanish)
│   ├── errors/                     # Error handling
│   │   └── app_exception.dart     # Custom exception classes
│   ├── providers/                  # Global Riverpod providers
│   │   ├── supabase_provider.dart
│   │   ├── storage_provider.dart
│   │   └── notification_provider.dart
│   ├── routing/                    # Navigation
│   │   └── app_router.dart        # GoRouter configuration
│   ├── services/                   # Core services
│   │   ├── supabase_service.dart  # Supabase client wrapper
│   │   ├── storage_service.dart   # Local storage (Hive + SharedPreferences)
│   │   └── notification_service.dart # Firebase Cloud Messaging
│   └── utils/                      # Utility functions
│       ├── validators.dart        # Form validators
│       ├── formatters.dart        # Data formatters
│       └── extensions.dart        # Dart extensions
│
├── models/                         # Data models
│   └── .gitkeep                   # (Models will be created in task 3)
│
├── repositories/                   # Repository layer
│   └── .gitkeep                   # (Repositories will be created in subsequent tasks)
│
├── screens/                        # UI screens
│   └── .gitkeep                   # (Screens will be created in subsequent tasks)
│
├── widgets/                        # Reusable widgets
│   └── shared/                    # Shared widgets
│       ├── bottom_sheets/         # Bottom sheet components
│       │   ├── base_bottom_sheet.dart
│       │   ├── form_bottom_sheet.dart
│       │   └── confirmation_bottom_sheet.dart
│       ├── custom_button.dart
│       ├── custom_text_field.dart
│       ├── loading_indicator.dart
│       ├── error_widget.dart
│       └── empty_state_widget.dart
│
└── main.dart                       # App entry point

assets/
├── env/
│   └── .env                       # Environment variables (Supabase credentials)
└── design/                        # UI mockups
    ├── Captura de pantalla 2025-11-30 a la(s) 8.48.59 p. m..png
    └── Captura de pantalla 2025-11-30 a la(s) 8.49.38 p. m..png
```

## Key Dependencies

### State Management & Architecture
- **flutter_riverpod**: State management
- **go_router**: Declarative routing

### Backend & Database
- **supabase_flutter**: Backend as a Service (Auth, Database, Storage)

### Local Storage
- **hive**: NoSQL local database for offline caching
- **shared_preferences**: Key-value storage for settings

### Notifications
- **firebase_messaging**: Push notifications
- **firebase_core**: Firebase initialization

### Utilities
- **flutter_dotenv**: Environment variable management
- **intl**: Internationalization and date formatting

### Testing
- **faker**: Generate test data for property-based testing

## Architecture Pattern

### Riverpod + Repository Pattern

**Data Flow:**
```
UI Widget → Riverpod Provider → Repository → Supabase Service → PostgreSQL
     ↑                                                    ↓
     └──────────── State Update ←────────────────────────┘
```

**Layers:**
1. **UI Layer**: Screens and widgets
2. **State Management**: Riverpod providers
3. **Repository Layer**: Business logic and data access
4. **Services Layer**: Shared services (Supabase, Storage, Notifications)
5. **Models**: Data entities

## UI Pattern: Bottom Sheets

All modal interactions use Bottom Sheets instead of traditional dialogs:

- **BaseBottomSheet**: Foundation with handle and rounded corners
- **FormBottomSheet**: For forms with save/cancel actions
- **ConfirmationBottomSheet**: For confirmation dialogs

## Environment Configuration

The app uses environment variables stored in `assets/env/.env`:
- `API_URL_SUPABASE`: Supabase project URL
- `API_KEY_SUPABASE`: Supabase anonymous key

## Next Steps

The following tasks will implement:
1. Core infrastructure (error handling, services)
2. Data models
3. Authentication module
4. Feature modules (Home, Catalog, Reservations, Orders, etc.)
5. Admin, Kitchen, and Reports modules
6. Role-based navigation
7. Offline support
8. UI/UX polish

## Design Reference

All screens should follow the design mockups in `assets/design/`:
- Color scheme and typography
- Spacing and layout
- Component styling
- Navigation patterns
