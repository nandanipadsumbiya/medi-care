import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/medicine_model.dart';
import '../database/database_helper.dart';
import '../controller/main_controller.dart';

class ClockReminderService extends GetxService {
  Timer? _clockTimer;
  final FlutterLocalNotificationsPlugin _notificationsPlugin = 
      FlutterLocalNotificationsPlugin();
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  // Track notifications already sent today to avoid duplicates
  final Set<String> _sentNotificationsToday = <String>{};
  
  @override
  void onInit() {
    super.onInit();
    _initializeClockReminder();
  }

  @override
  void onClose() {
    _clockTimer?.cancel();
    super.onClose();
  }

  /// Initialize the clock-based reminder system
  Future<void> _initializeClockReminder() async {
    try {
      await _initializeNotifications();
      _startClockTimer();
      print('🕒 Clock Reminder Service initialized');
    } catch (e) {
      print('❌ Error initializing Clock Reminder Service: $e');
    }
  }

  /// Initialize notifications with WhatsApp-like style
  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(initSettings);

    // Create WhatsApp-like notification channel for Android
    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'medicine_clock_reminders',
        'Medicine Clock Reminders',
        description: 'Real-time medicine reminders when time matches',
        importance: Importance.max,
        enableVibration: true,
        enableLights: true,
        ledColor: Color(0xFF00FF00), // Green LED like WhatsApp
        playSound: true,
        showBadge: true,
      );

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  /// Start the clock timer that checks every minute
  void _startClockTimer() {
    // Cancel any existing timer
    _clockTimer?.cancel();
    
    // Calculate next minute boundary for precise timing
    final now = DateTime.now();
    final nextMinute = DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
    final initialDelay = nextMinute.difference(now);

    // Start timer at the next minute boundary
    Timer(initialDelay, () {
      _checkMedicineReminders();
      
      // Then check every minute exactly
      _clockTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
        _checkMedicineReminders();
      });
    });

    print('🕒 Clock timer started - will check every minute at :00 seconds');
  }

  /// Check if any medicines need reminders at the current time
  Future<void> _checkMedicineReminders() async {
    try {
      final currentUser = Get.find<MainController>().getCurrentUser();
      if (currentUser == null) return;

      final now = DateTime.now();
      final currentTime = TimeOfDay(hour: now.hour, minute: now.minute);
      
      // Get today's medicines
      final todaysMedicines = await _databaseHelper.getTodaysMedicines(currentUser.id);
      
      print('🕒 Clock check at ${_formatTime(currentTime)} - Found ${todaysMedicines.length} medicines for today');

      for (final medicine in todaysMedicines) {
        final medicineTime = TimeOfDay(
          hour: medicine.startDate.hour,
          minute: medicine.startDate.minute,
        );

        // Create unique key for today's notification for this medicine
        final notificationKey = '${medicine.id}_${now.year}-${now.month}-${now.day}';

        // Check if time matches and notification not sent today
        if (_timesMatch(currentTime, medicineTime) && 
            !_sentNotificationsToday.contains(notificationKey)) {
          
          await _sendWhatsAppStyleNotification(medicine);
          _sentNotificationsToday.add(notificationKey);
          
          print('💊 Sent reminder for ${medicine.medicineName} at ${_formatTime(medicineTime)}');
        }
      }

      // Clear sent notifications at midnight
      _clearSentNotificationsIfNewDay();

    } catch (e) {
      print('❌ Error checking medicine reminders: $e');
    }
  }

  /// Check if two times match (hour and minute)
  bool _timesMatch(TimeOfDay current, TimeOfDay medicine) {
    return current.hour == medicine.hour && current.minute == medicine.minute;
  }

  /// Send WhatsApp-style notification
  Future<void> _sendWhatsAppStyleNotification(MedicineModel medicine) async {
    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'medicine_clock_reminders',
      'Medicine Clock Reminders',
      channelDescription: 'Real-time medicine reminders when time matches',
      importance: Importance.max,
      priority: Priority.high,
      
      // WhatsApp-like notification style
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 250, 250, 250]), // WhatsApp vibration pattern
      enableLights: true,
      ledColor: Color(0xFF00FF00), // Green LED
      ledOnMs: 1000,
      ledOffMs: 500,
      
      // Visual styling like WhatsApp
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF25D366), // WhatsApp green
      showWhen: true,
      category: AndroidNotificationCategory.reminder,
      
      // Big text style for longer content
      styleInformation: BigTextStyleInformation(
        'Time to take your ${medicine.medicineName}!\n\n'
        '💊 Dosage: ${medicine.dosage}\n'
        '⏰ Time: ${_formatTime(TimeOfDay(hour: medicine.startDate.hour, minute: medicine.startDate.minute))}\n'
        '📅 Frequency: ${medicine.frequency}',
        htmlFormatBigText: false,
        contentTitle: '💊 Medicine Reminder',
        htmlFormatContentTitle: false,
        summaryText: 'MediCare',
        htmlFormatSummaryText: false,
      ),
      
      // Action buttons like WhatsApp
      actions: [
        AndroidNotificationAction(
          'taken',
          '✅ Taken',
          titleColor: Color(0xFF25D366),
        ),
        AndroidNotificationAction(
          'snooze',
          '⏰ Snooze 5min',
          titleColor: Color(0xFFFF9800),
        ),
      ],
      
      // Auto-cancel and ongoing
      autoCancel: true,
      ongoing: false,
      playSound: true,
      sound: null, // Use default sound like WhatsApp
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'medicine_reminder',
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Generate unique notification ID
    final notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    await _notificationsPlugin.show(
      notificationId,
      '💊 Medicine Time!',
      'Time to take ${medicine.medicineName} (${medicine.dosage})',
      notificationDetails,
      payload: 'medicine_${medicine.id}',
    );

    // Show in-app notification dialog if app is open
    _showInAppNotification(medicine);
  }

  /// Show in-app notification dialog similar to WhatsApp popup
  void _showInAppNotification(MedicineModel medicine) {
    if (Get.isDialogOpen == true) return; // Don't stack dialogs

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Medicine icon with green circle (WhatsApp style)
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medication,
                  size: 40,
                  color: Color(0xFF25D366),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Title
              const Text(
                '💊 Medicine Time!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1f2937),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Medicine details
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.medicineName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF25D366),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Dosage: ${medicine.dosage}'),
                    Text('Frequency: ${medicine.frequency}'),
                    Text('Time: ${_formatTime(TimeOfDay(hour: medicine.startDate.hour, minute: medicine.startDate.minute))}'),
                    if (medicine.notes != null) ...[
                      const SizedBox(height: 4),
                      Text('Notes: ${medicine.notes}', style: TextStyle(color: Colors.grey[600])),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Action buttons (WhatsApp style)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Get.back();
                        _snoozeMedicine(medicine);
                      },
                      icon: const Icon(Icons.snooze, color: Color(0xFFFF9800)),
                      label: const Text('Snooze 5min'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFF9800),
                        side: const BorderSide(color: Color(0xFFFF9800)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back();
                        _markMedicineAsTaken(medicine);
                      },
                      icon: const Icon(Icons.check, color: Colors.white),
                      label: const Text('Taken'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  /// Snooze medicine for 5 minutes
  void _snoozeMedicine(MedicineModel medicine) {
    final snoozeTime = DateTime.now().add(const Duration(minutes: 5));
    
    Get.snackbar(
      '⏰ Snoozed',
      'Reminder snoozed for 5 minutes',
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFFF9800),
      colorText: Colors.white,
      icon: const Icon(Icons.snooze, color: Colors.white),
      duration: const Duration(seconds: 3),
    );

    // Schedule snooze notification
    Timer(const Duration(minutes: 5), () {
      _sendWhatsAppStyleNotification(medicine);
    });
  }

  /// Mark medicine as taken
  void _markMedicineAsTaken(MedicineModel medicine) {
    Get.snackbar(
      '✅ Great!',
      'Medicine marked as taken',
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF25D366),
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      duration: const Duration(seconds: 3),
    );

    // Here you could save to database that medicine was taken
    // await _databaseHelper.markMedicineAsTaken(medicine.id, DateTime.now());
  }

  /// Clear sent notifications if it's a new day
  void _clearSentNotificationsIfNewDay() {
    final now = DateTime.now();
    if (now.hour == 0 && now.minute == 0) {
      _sentNotificationsToday.clear();
      print('🗑️ Cleared sent notifications for new day');
    }
  }

  /// Format TimeOfDay to readable string
  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Stop the clock reminder service
  void stopClockReminder() {
    _clockTimer?.cancel();
    _sentNotificationsToday.clear();
    print('🛑 Clock Reminder Service stopped');
  }

  /// Start the clock reminder service
  void startClockReminder() {
    _startClockTimer();
    print('▶️ Clock Reminder Service started');
  }

  /// Get debug info
  Map<String, dynamic> getDebugInfo() {
    return {
      'isActive': _clockTimer?.isActive ?? false,
      'sentNotificationsToday': _sentNotificationsToday.length,
      'nextCheck': DateTime.now().add(const Duration(minutes: 1)).toString(),
    };
  }
}
