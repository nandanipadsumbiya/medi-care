[//]: # (# WARP.md)

[//]: # ()
[//]: # (This file provides guidance to WARP &#40;warp.dev&#41; when working with code in this repository.)

[//]: # ()
[//]: # (## Project Overview)

[//]: # ()
[//]: # (**MediCare** is a Flutter-based medicine reminder application that helps users manage their medication schedules with local notifications.)

[//]: # ()
[//]: # (### Technology Stack)

[//]: # (- **Framework**: Flutter SDK 3.32.8)

[//]: # (- **Language**: Dart 3.8.1)

[//]: # (- **State Management**: GetX &#40;Get 4.7.2&#41;)

[//]: # (- **Database**: SQLite via sqflite 2.4.2)

[//]: # (- **Notifications**: flutter_local_notifications 19.4.0)

[//]: # (- **Background Tasks**: android_alarm_manager_plus 4.0.8)

[//]: # (- **Permissions**: permission_handler 11.4.0)

[//]: # ()
[//]: # (## Architecture Overview)

[//]: # ()
[//]: # (### Core Architecture Pattern)

[//]: # (- **MVC Pattern** with GetX controllers)

[//]: # (- **Repository Pattern** via DatabaseHelper)

[//]: # (- **Service Layer** for notifications and external integrations)

[//]: # (- **Reactive Programming** using GetX observables &#40;.obs&#41;)

[//]: # ()
[//]: # (### Key Components)

[//]: # ()
[//]: # (#### 1. Controllers &#40;lib/controller/&#41;)

[//]: # (- `MainController`: App-wide state, navigation, user session)

[//]: # (- `MedicinesController`: Medicine CRUD operations, today's medicines logic)

[//]: # (- `NotificationController`: Notification scheduling and management)

[//]: # (- `LoginController`: Authentication logic)

[//]: # (- `ProfileController`: User profile management)

[//]: # ()
[//]: # (#### 2. Services &#40;lib/services/&#41;)

[//]: # (- `NotificationService`: Core notification functionality, platform-specific implementations)

[//]: # (- Handles Android alarm manager integration and iOS notification categories)

[//]: # ()
[//]: # (#### 3. Database &#40;lib/database/&#41;)

[//]: # (- `DatabaseHelper`: SQLite operations, schema management)

[//]: # (- **Tables**: `users`, `medicines`, `medicine_reminders`)

[//]: # (- Uses SHA-256 password hashing)

[//]: # ()
[//]: # (#### 4. Models &#40;lib/models/&#41;)

[//]: # (- `UserModel`: User data structure)

[//]: # (- `MedicineModel`: Medicine data with notification scheduling info)

[//]: # ()
[//]: # (## Common Development Commands)

[//]: # ()
[//]: # (### Build and Run)

[//]: # (```bash)

[//]: # (# Get dependencies)

[//]: # (flutter pub get)

[//]: # ()
[//]: # (# Run app in debug mode)

[//]: # (flutter run)

[//]: # ()
[//]: # (# Run on specific device)

[//]: # (flutter run -d <device-id>)

[//]: # ()
[//]: # (# Build APK for Android)

[//]: # (flutter build apk)

[//]: # ()
[//]: # (# Build for release)

[//]: # (flutter build apk --release)

[//]: # (```)

[//]: # ()
[//]: # (### Development Tools)

[//]: # (```bash)

[//]: # (# Code analysis)

[//]: # (flutter analyze)

[//]: # ()
[//]: # (# Check for outdated packages)

[//]: # (flutter pub outdated)

[//]: # ()
[//]: # (# Clean build cache)

[//]: # (flutter clean)

[//]: # ()
[//]: # (# Run tests)

[//]: # (flutter test)

[//]: # (```)

[//]: # ()
[//]: # (### Device and Platform Commands)

[//]: # (```bash)

[//]: # (# List available devices)

[//]: # (flutter devices)

[//]: # ()
[//]: # (# Check Flutter installation)

[//]: # (flutter doctor)

[//]: # ()
[//]: # (# Check for platform-specific issues)

[//]: # (flutter doctor -v)

[//]: # (```)

[//]: # ()
[//]: # (## Critical Code Patterns)

[//]: # ()
[//]: # (### GetX Controller Initialization)

[//]: # (Controllers use `Get.find<>&#40;&#41;` for dependency injection. Services are initialized globally in `main.dart`:)

[//]: # ()
[//]: # (```dart)

[//]: # (// Global service initialization)

[//]: # (Get.put&#40;NotificationService&#40;&#41;&#41;;)

[//]: # (Get.put&#40;NotificationController&#40;&#41;&#41;;)

[//]: # (```)

[//]: # ()
[//]: # (### Database Operations)

[//]: # (All database operations go through `DatabaseHelper` singleton:)

[//]: # ()
[//]: # (```dart)

[//]: # (final dbHelper = DatabaseHelper&#40;&#41;;)

[//]: # (await dbHelper.getMedicinesByUserId&#40;userId&#41;;)

[//]: # (```)

[//]: # ()
[//]: # (### Today's Medicines Logic)

[//]: # (The `getTodaysMedicines&#40;&#41;` query finds medicines active today:)

[//]: # (- `start_date <= today`)

[//]: # (- `end_date >= today OR end_date IS NULL`)

[//]: # ()
[//]: # (### Notification Scheduling)

[//]: # (Notifications are scheduled when:)

[//]: # (1. New medicine is added &#40;`AddMedicinePage`&#41;)

[//]: # (2. Today's medicines are loaded &#40;`MedicinesController.loadTodaysMedicines&#40;&#41;`&#41;)

[//]: # (3. Manual refresh via debug interface)

[//]: # ()
[//]: # (## Common Issues and Solutions)

[//]: # ()
[//]: # (### Notification Problems)

[//]: # (1. **Permissions**: App requires multiple Android permissions &#40;POST_NOTIFICATIONS, SCHEDULE_EXACT_ALARM, SYSTEM_ALERT_WINDOW&#41;)

[//]: # (2. **Sound Issues**: Removed custom sound files, using default system sounds)

[//]: # (3. **Background Execution**: Uses AndroidAlarmManager for critical notifications)

[//]: # ()
[//]: # (### Debug Interface)

[//]: # (Home screen has "Debug Notifications" button that provides:)

[//]: # (- Today's medicines console logging &#40;`medicinesController.logTodaysMedicinesInfo&#40;&#41;`&#41;)

[//]: # (- Immediate notification testing)

[//]: # (- System diagnostics)

[//]: # (- Notification refresh functionality)

[//]: # ()
[//]: # (### Database Schema Issues)

[//]: # (- Always use ISO 8601 string format for DateTime storage)

[//]: # (- `end_date` can be NULL for indefinite medications)

[//]: # (- Foreign key constraints are enforced)

[//]: # ()
[//]: # (## Navigation Structure)

[//]: # ()
[//]: # (### Route Management)

[//]: # (- Uses GetX named routes &#40;`AppRoutes` class&#41;)

[//]: # (- Main navigation: `MainScreen` with bottom tabs)

[//]: # (- Bindings pattern for controller initialization)

[//]: # ()
[//]: # (### Screen Hierarchy)

[//]: # (```)

[//]: # (LoginPage → MainScreen &#40;Bottom Navigation&#41;)

[//]: # (├── HomeTab &#40;Today's medicines, quick actions&#41;)

[//]: # (├── MedicinesTab &#40;All medicines, search, CRUD&#41;)

[//]: # (└── ProfileTab &#40;User settings, statistics&#41;)

[//]: # (```)

[//]: # ()
[//]: # (## Key Files for Modification)

[//]: # ()
[//]: # (### For Notification Issues:)

[//]: # (- `lib/services/notification_service.dart` - Core notification logic)

[//]: # (- `lib/controller/notification_controller.dart` - UI integration)

[//]: # (- `android/app/src/main/AndroidManifest.xml` - Android permissions)

[//]: # ()
[//]: # (### For Database Changes:)

[//]: # (- `lib/database/database_helper.dart` - Schema and queries)

[//]: # (- `lib/models/*.dart` - Data models)

[//]: # ()
[//]: # (### For UI Changes:)

[//]: # (- `lib/screens/*.dart` - Page implementations)

[//]: # (- `lib/controller/*.dart` - Business logic)

[//]: # ()
[//]: # (## Testing and Debugging)

[//]: # ()
[//]: # (### Notification Testing)

[//]: # (Use the debug interface in HomeTab:)

[//]: # (1. Click "Debug Notifications" button)

[//]: # (2. "Log Today's Medicines" - Shows console output of active medicines)

[//]: # (3. "Test Notification" - Sends immediate notification)

[//]: # (4. "Run Diagnostics" - Comprehensive system check)

[//]: # (5. "Refresh Notifications" - Re-schedules today's notifications)

[//]: # ()
[//]: # (### Console Output)

[//]: # (Look for these debug patterns:)

[//]: # (- `🔄 Initializing NotificationService...`)

[//]: # (- `✅ NotificationService initialized successfully`)

[//]: # (- `📊 === TODAY'S MEDICINES DEBUG INFO ===`)

[//]: # (- `✅ Scheduled notifications for X medicines today`)

[//]: # ()
[//]: # (### Common Error Patterns)

[//]: # (- `❌ Error initializing NotificationService:` - Check permissions)

[//]: # (- `⚠️ Permission request error:` - Manual permission grant needed)

[//]: # (- `Failed to schedule notification:` - Check medicine data validity)

[//]: # ()
[//]: # (## Platform-Specific Notes)

[//]: # ()
[//]: # (### Android)

[//]: # (- Requires API level permissions for exact alarms &#40;Android 12+&#41;)

[//]: # (- Uses AlarmManager for background notifications)

[//]: # (- Custom notification channel configuration)

[//]: # ()
[//]: # (### iOS)

[//]: # (- Uses Darwin notification categories)

[//]: # (- Different permission request flow)

[//]: # (- Limited background processing)

[//]: # ()
[//]: # (### Windows &#40;Development&#41;)

[//]: # (- Flutter doctor may show Visual Studio issues &#40;non-critical for this app&#41;)

[//]: # (- Android Studio version conflicts &#40;use 2025.1.2 if available&#41;)
