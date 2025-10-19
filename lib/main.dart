import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/login_page.dart';
import 'config/app_routes.dart';
import 'services/notification_service.dart';
import 'services/clock_reminder_service.dart';
import 'controller/notification_controller.dart';
import 'controller/main_controller.dart';
import 'utils/notification_debug.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize core controllers and services globally
  Get.put(MainController(), permanent: true);
  Get.put(NotificationService());
  Get.put(NotificationController());
  Get.put(ClockReminderService()); // Real-time clock-based reminders
  
  // Run notification diagnostics (in debug mode)
  try {
    await Future.delayed(const Duration(milliseconds: 1000)); // Wait for services to initialize
    await NotificationDebugHelper.runDiagnostics();
  } catch (e) {
    print('🔍 Diagnostics skipped: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MediCare - Medicine Reminder',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.login,
      getPages: AppRoutes.routes,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        // Custom theme configurations
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
      ),
      home: LoginPage(),
    );
  }
}

