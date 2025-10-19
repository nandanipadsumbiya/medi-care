import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/notification_service.dart';
import '../models/medicine_model.dart';

class NotificationController extends GetxController {
  // Service instance
  final NotificationService _notificationService = Get.find<NotificationService>();

  // Observable variables
  var isNotificationEnabled = true.obs;      // true/false
  var pendingNotifications = <String>[].obs; // list of scheduled reminders

  @override
  void onInit() {
    super.onInit();
    _checkNotificationPermission(); // check permission at startup
    _loadPendingNotifications();    // load reminders
  }

  /// ✅ Check if notifications are enabled
  Future<void> _checkNotificationPermission() async {
    try {
      final enabled = await _notificationService.areNotificationsEnabled();
      isNotificationEnabled.value = enabled;
    } catch (e) {
      print('Error checking notification permission: $e');
    }
  }

  /// ✅ Load all scheduled reminders
  Future<void> _loadPendingNotifications() async {
    try {
      final pending = await _notificationService.getPendingNotifications();
      pendingNotifications.value =
          pending.map((n) => n.title ?? 'Unknown').toList();
    } catch (e) {
      print('Error loading pending notifications: $e');
    }
  }

  /// ✅ Schedule a medicine reminder
  Future<void> scheduleNotificationForMedicine(MedicineModel medicine) async {
    try {
      await _notificationService.scheduleMedicineNotification(medicine);
      await _loadPendingNotifications();

      Get.snackbar(
        'Reminder Set',
        'Daily reminder for ${medicine.medicineName} at ${_formatTime(medicine.startDate)}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Failed',
        'Could not schedule notification: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// ✅ Cancel a specific medicine reminder
  Future<void> cancelNotificationForMedicine(int medicineId) async {
    try {
      await _notificationService.cancelMedicineNotification(medicineId);
      await _loadPendingNotifications();

      Get.snackbar(
        'Cancelled',
        'Reminder cancelled for medicine ID $medicineId',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Failed',
        'Could not cancel notification: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// ✅ Send test notification
  Future<void> testNotification() async {
    try {
      await _notificationService.showImmediateNotification(
        'Test Reminder',
        'This is a test notification from MediCare.',
        payload: 'test_notification',
      );

      Get.snackbar(
        'Test Sent',
        'Check your notification panel',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Failed',
        'Could not send test notification: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// ✅ Cancel all reminders
  Future<void> cancelAllNotifications() async {
    bool? confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Cancel All Reminders'),
        content: const Text('Do you want to cancel all medicine reminders?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Yes', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _notificationService.cancelAllNotifications();
      await _loadPendingNotifications();

      Get.snackbar(
        'All Cancelled',
        'All reminders have been cancelled',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// ✅ Simple Settings Screen
  Widget getNotificationSettingsScreen() {
    return Obx(() => Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status
          Card(
            child: ListTile(
              leading: Icon(
                isNotificationEnabled.value
                    ? Icons.notifications_active
                    : Icons.notifications_off,
                color: isNotificationEnabled.value
                    ? Colors.green
                    : Colors.red,
              ),
              title: Text(isNotificationEnabled.value
                  ? 'Notifications Enabled'
                  : 'Notifications Disabled'),
              subtitle: Text(isNotificationEnabled.value
                  ? 'You will receive reminders'
                  : 'Enable notifications in system settings'),
            ),
          ),

          // Test Notification
          Card(
            child: ListTile(
              leading: const Icon(Icons.science, color: Colors.blue),
              title: const Text('Test Notification'),
              subtitle: const Text('Send a test notification'),
              onTap: testNotification,
            ),
          ),

          // Pending Reminders
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pending Reminders',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('${pendingNotifications.length} scheduled'),
                  ...pendingNotifications.map(
                        (n) => Text('• $n',
                        style: TextStyle(color: Colors.grey[600])),
                  ),
                ],
              ),
            ),
          ),

          // Cancel All
          Card(
            child: ListTile(
              leading: const Icon(Icons.clear_all, color: Colors.red),
              title: const Text('Cancel All'),
              subtitle: const Text('Remove all scheduled reminders'),
              onTap: cancelAllNotifications,
            ),
          ),
        ],
      ),
    ));
  }

  /// Format time as HH:mm
  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
