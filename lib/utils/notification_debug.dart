import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/notification_service.dart';
import '../controller/notification_controller.dart';

class NotificationDebugHelper {
  static Future<void> runDiagnostics() async {
    print('\n🔍 === NOTIFICATION DIAGNOSTICS ===');
    
    try {
      // 1. Check platform
      print('📱 Platform: ${Platform.operatingSystem}');
      
      // 2. Check permissions
      await _checkPermissions();
      
      // 3. Check notification service
      await _checkNotificationService();
      
      // 4. Test basic notification
      await _testBasicNotification();
      
      print('✅ Diagnostics completed');
      
    } catch (e) {
      print('❌ Diagnostics failed: $e');
    }
    
    print('=== END DIAGNOSTICS ===\n');
  }
  
  static Future<void> _checkPermissions() async {
    print('\n🔐 Checking Permissions...');
    
    if (Platform.isAndroid) {
      final permissions = [
        Permission.notification,
        Permission.scheduleExactAlarm,
        Permission.systemAlertWindow,
      ];
      
      for (var permission in permissions) {
        try {
          final status = await permission.status;
          print('  ${permission.toString()}: ${status.toString()}');
          
          if (status.isDenied) {
            print('    ⚠️ Permission is denied');
          }
        } catch (e) {
          print('  ❌ Error checking ${permission.toString()}: $e');
        }
      }
    } else {
      print('  📱 iOS permissions are handled differently');
    }
  }
  
  static Future<void> _checkNotificationService() async {
    print('\n🔔 Checking Notification Service...');
    
    try {
      final notificationService = Get.find<NotificationService>();
      print('  ✅ NotificationService found in GetX');
      
      // Check if notifications are enabled
      final enabled = await notificationService.areNotificationsEnabled();
      print('  📳 Notifications enabled: $enabled');
      
      // Check pending notifications
      final pending = await notificationService.getPendingNotifications();
      print('  📋 Pending notifications: ${pending.length}');
      
    } catch (e) {
      print('  ❌ Error checking notification service: $e');
    }
  }
  
  static Future<void> _testBasicNotification() async {
    print('\n🧪 Testing Basic Notification...');
    
    try {
      final notificationService = Get.find<NotificationService>();
      
      await notificationService.showImmediateNotification(
        'Test Notification',
        'If you see this, notifications are working!',
        payload: 'test_debug',
      );
      
      print('  ✅ Test notification sent');
      
    } catch (e) {
      print('  ❌ Error sending test notification: $e');
    }
  }
  
  /// Show debug dialog in the app
  static void showDebugDialog() {
    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.bug_report, color: Colors.blue),
            SizedBox(width: 8),
            Text('Notification Debug'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose a debug action:'),
            const SizedBox(height: 16),
            
            // Run diagnostics button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.back();
                  runDiagnostics();
                  Get.snackbar(
                    'Diagnostics',
                    'Check console/logs for detailed results',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.blue,
                    colorText: Colors.white,
                  );
                },
                icon: const Icon(Icons.search),
                label: const Text('Run Diagnostics'),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Test notification button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.back();
                  _testBasicNotification();
                },
                icon: const Icon(Icons.notifications),
                label: const Text('Test Notification'),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Check permissions button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.back();
                  _requestAllPermissions();
                },
                icon: const Icon(Icons.security),
                label: const Text('Request Permissions'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  static Future<void> _requestAllPermissions() async {
    print('\n🔐 Requesting all permissions...');
    
    if (Platform.isAndroid) {
      final permissions = [
        Permission.notification,
        Permission.scheduleExactAlarm,
        Permission.systemAlertWindow,
      ];
      
      for (var permission in permissions) {
        try {
          final status = await permission.request();
          print('  ${permission.toString()}: ${status.toString()}');
        } catch (e) {
          print('  ❌ Error requesting ${permission.toString()}: $e');
        }
      }
      
      Get.snackbar(
        'Permissions',
        'Permission requests completed - check console for details',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }
}
