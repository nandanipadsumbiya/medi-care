import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:get/get.dart';

import '../models/medicine_model.dart';
import '../database/database_helper.dart';

class NotificationService extends GetxService {
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'medicine_reminder_channel';
  static const String _channelName = 'Medicine Reminders';
  static const String _channelDescription = 'Notifications for medicine reminders';

  // Notification sound and priority settings
  static const AndroidNotificationDetails _androidNotificationDetails =
      AndroidNotificationDetails(
    _channelId,
    _channelName,
    channelDescription: _channelDescription,
    importance: Importance.max,
    priority: Priority.high,
    enableVibration: true,
    playSound: true,
    // Use default notification sound instead of custom sound file
    // vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]),
    enableLights: true,
    color: Color.fromARGB(255, 255, 0, 0),
    ledColor: Color.fromARGB(255, 255, 0, 0),
    ledOnMs: 1000,
    ledOffMs: 500,
    ticker: 'Medicine Reminder',
    ongoing: true,
    autoCancel: false,
    fullScreenIntent: true,
  );

  static const DarwinNotificationDetails _iosNotificationDetails =
      DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
    // Use default system sound instead of custom sound file
    categoryIdentifier: 'medicine_category',
    interruptionLevel: InterruptionLevel.critical,
  );

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: _androidNotificationDetails,
    iOS: _iosNotificationDetails,
  );


  @override
  void onReady() {
    super.onReady();
    _initializeNotifications();
    _initializeAlarmManager();
  }


  /// Initialize notification service
  Future<void> _initializeNotifications() async {
    try {
      // Initialize timezone data
      print('🌍 Initializing timezones...');
      tz.initializeTimeZones();
      print('✅ Timezones initialized');
    } catch (e) {
      print('⚠️ Timezone initialization error: $e');
      // Continue with default timezone
    }

    // Android initialization settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      notificationCategories: [
        DarwinNotificationCategory(
          'medicine_category',
          actions: <DarwinNotificationAction>[
            // DarwinNotificationAction.plain('take_medicine', 'Take Medicine'),
            // DarwinNotificationAction.plain('snooze', 'Snooze (5 min)'),
          ],
        ),
      ],
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      print('🔔 Initializing notification plugin...');
      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
      );
      print('✅ Notification plugin initialized');
    } catch (e) {
      print('❌ Notification plugin initialization failed: $e');
      throw e; // Re-throw to handle in caller
    }

    // Request permissions
    try {
      print('🔐 Requesting permissions...');
      await _requestPermissions();
      print('✅ Permissions requested');
    } catch (e) {
      print('⚠️ Permission request error: $e');
      // Continue even if some permissions fail
    }
  }

  /// Initialize alarm manager for background processing
  Future<void> _initializeAlarmManager() async {
    if (Platform.isAndroid) {
      try {
        print('⏰ Initializing Android Alarm Manager...');
        await AndroidAlarmManager.initialize();
        print('✅ Android Alarm Manager initialized');
      } catch (e) {
        print('⚠️ Android Alarm Manager initialization failed: $e');
        // Continue without alarm manager - basic notifications will still work
      }
    }
  }

  /// Request necessary permissions
  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      // Request notification permission for Android 13+
      await Permission.notification.request();

      // Request exact alarm permission for Android 12+
      if (await Permission.scheduleExactAlarm.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }

      // Request system alert window permission for full screen intent
      if (await Permission.systemAlertWindow.isDenied) {
        await Permission.systemAlertWindow.request();
      }

      // Create notification channel
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelId,
              _channelName,
              description: _channelDescription,
              importance: Importance.max,
              enableVibration: true,
              playSound: true,
              enableLights: true,
            ),
          );
    }

    if (Platform.isIOS) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
            critical: true,
          );
    }
  }

  /// Schedule notification for a medicine
  Future<void> scheduleMedicineNotification(MedicineModel medicine) async {
    try {
      final int notificationId = medicine.id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);

      // Schedule daily recurring notification
      await _scheduleRepeatingNotification(
        notificationId,
        medicine.medicineName,
        'Time to take your ${medicine.medicineName} - ${medicine.dosage}',
        medicine.startDate,
        medicine.endDate,
      );

      // Schedule alarm for critical reminder
      if (Platform.isAndroid) {
        await _scheduleAlarm(notificationId, medicine);
      }

      print('✅ Scheduled notification for ${medicine.medicineName}');
    } catch (e) {
      print('❌ Error scheduling notification: $e');
    }
  }

  /// Schedule repeating notification
  Future<void> _scheduleRepeatingNotification(
    int id,
    String title,
    String body,
    DateTime scheduledTime,
    DateTime? endTime,
  ) async {
    final tz.TZDateTime tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      '💊 Medicine Reminder',
      '$title\n$body',
      tzScheduledTime,
      _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // Daily repeat
      payload: 'medicine_$id',
    );
  }

  /// Schedule alarm with alarm manager (Android only)
  Future<void> _scheduleAlarm(int id, MedicineModel medicine) async {
    if (!Platform.isAndroid) return;

    // Calculate next alarm time
    final now = DateTime.now();
    var nextAlarmTime = DateTime(
      now.year,
      now.month,
      now.day,
      medicine.startDate.hour,
      medicine.startDate.minute,
    );

    // If time has passed today, schedule for tomorrow
    if (nextAlarmTime.isBefore(now)) {
      nextAlarmTime = nextAlarmTime.add(const Duration(days: 1));
    }

    // Schedule alarm with alarm manager for critical notification
    await AndroidAlarmManager.periodic(
      const Duration(days: 1),
      id,
      _alarmCallback,
      startAt: nextAlarmTime,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
      allowWhileIdle: true,
      params: {
        'medicineId': medicine.id,
        'medicineName': medicine.medicineName,
        'dosage': medicine.dosage,
      },
    );

  }

  /// Cancel notification for a medicine
  Future<void> cancelMedicineNotification(int medicineId) async {
    await _flutterLocalNotificationsPlugin.cancel(medicineId);

    if (Platform.isAndroid) {
      await AndroidAlarmManager.cancel(medicineId);
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();

    if (Platform.isAndroid) {
      // Note: AndroidAlarmManager doesn't have cancelAll, need to cancel individually
    }
  }

  /// Show immediate notification (for testing)
  Future<void> showImmediateNotification(
    String title,
    String body, {
    String? payload,
  }) async {
    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '💊 $title',
      body,
      _notificationDetails,
      payload: payload,
    );
  }

  /// Handle notification tap
  static void _onDidReceiveNotificationResponse(NotificationResponse response) {
    final String? payload = response.payload;

    if (payload != null) {
      print('Notification tapped with payload: $payload');

      if (payload.startsWith('medicine_')) {
        final medicineId = payload.split('_')[1];
        // Navigate to medicine details or show reminder dialog
        _showMedicineReminderDialog(medicineId);
      }
    }
  }

  // Note: _onDidReceiveLocalNotification callback removed as it's deprecated in newer versions

  /// Alarm callback for background processing
  @pragma('vm:entry-point')
  @pragma('vm:entry-point')
  static Future<void> _alarmCallback(int alarmId) async {
    print('🚨 ALARM TRIGGERED for id: $alarmId');

    await _flutterLocalNotificationsPlugin.show(
      alarmId,
      '🚨 URGENT: Medicine Reminder',
      'Time to take your medicine!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.max,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          // vibrationPattern: Int64List.fromList([0, 1000, 500, 1000, 500, 1000]),
          enableLights: true,
          color: Color.fromARGB(255, 255, 0, 0),
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
          ongoing: true,
          autoCancel: false,
          showWhen: true,
        ),
      ),
      payload: 'alarm_medicine_$alarmId',
    );
  }


  /// Show medicine reminder dialog
  static void _showMedicineReminderDialog(String medicineId) {
    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.medication, color: Colors.blue),
            SizedBox(width: 8),
            Text('Medicine Reminder'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.alarm, size: 50, color: Colors.orange),
            SizedBox(height: 16),
            Text(
              'Time to take your medicine!',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Did you take your medicine?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _snoozeMedicine(medicineId);
            },
            child: const Text('Snooze (5 min)'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _markMedicineAsTaken(medicineId);
            },
            child: const Text('Taken'),
          ),
        ],
      ),
    );
  }

  /// Snooze medicine reminder
  static void _snoozeMedicine(String medicineId) {
    // Schedule another notification after 5 minutes
    final snoozeTime = DateTime.now().add(const Duration(minutes: 5));

    _flutterLocalNotificationsPlugin.zonedSchedule(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '💊 Snoozed Reminder',
      'Don\'t forget to take your medicine!',
      tz.TZDateTime.from(snoozeTime, tz.local),
      _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: 'snooze_medicine_$medicineId',
    );

    Get.snackbar(
      'Snoozed',
      'Reminder snoozed for 5 minutes',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
  }

  /// Mark medicine as taken
  static void _markMedicineAsTaken(String medicineId) {
    // Here you could save to database that medicine was taken
    Get.snackbar(
      'Great!',
      'Medicine marked as taken',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  /// Get all pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    if (Platform.isAndroid) {
      final androidImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await androidImplementation?.areNotificationsEnabled() ?? false;
    }
    return true; // iOS handles this differently
  }
}
