import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/medicine_model.dart';
import '../database/database_helper.dart';
import '../controller/notification_controller.dart';
import 'main_controller.dart';

class MedicinesController extends GetxController {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  // Get the main controller to access current user
  MainController get mainController => Get.find<MainController>();
  
  // Get notification controller
  NotificationController get notificationController {
    try {
      return Get.find<NotificationController>();
    } catch (e) {
      // Notification controller might not be initialized yet
      return Get.put(NotificationController());
    }
  }

  // All medicines
  var allMedicines = <MedicineModel>[].obs;
  var isLoadingAllMedicines = false.obs;

  // Today's medicines
  var todaysMedicines = <MedicineModel>[].obs;
  var isLoadingTodaysMedicines = false.obs;

  // Search functionality
  var searchQuery = ''.obs;
  var filteredMedicines = <MedicineModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to search query changes
    debounce(searchQuery, (_) => _filterMedicines(), time: const Duration(milliseconds: 500));
    
    // Load medicines if user is already set
    if (mainController.isLoggedIn) {
      loadAllMedicines();
      loadTodaysMedicines();
    }
  }

  // Additional initialization if needed

  /// Load all medicines for the current user
  Future<void> loadAllMedicines() async {
    final currentUser = mainController.getCurrentUser();
    if (currentUser == null) return;

    try {
      isLoadingAllMedicines.value = true;
      final medicines = await _databaseHelper.getMedicinesByUserId(currentUser.id);
      allMedicines.value = medicines;
      _filterMedicines(); // Update filtered list
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load medicines: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingAllMedicines.value = false;
    }
  }

  /// Load today's medicines for the current user
  Future<void> loadTodaysMedicines() async {
    final currentUser = mainController.getCurrentUser();
    if (currentUser == null) return;

    try {
      isLoadingTodaysMedicines.value = true;
      final medicines = await _databaseHelper.getTodaysMedicines(currentUser.id);
      todaysMedicines.value = medicines;
      
      // Schedule notifications for today's medicines
      _scheduleNotificationsForTodaysMedicines(medicines);
      
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load today\'s medicines: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingTodaysMedicines.value = false;
    }
  }

  /// Delete a medicine
  Future<void> deleteMedicine(MedicineModel medicine) async {
    try {
      // Show confirmation dialog
      bool? confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Delete Medicine'),
          content: Text('Are you sure you want to delete ${medicine.medicineName}?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        bool success = await _databaseHelper.deleteMedicine(medicine.id!);
        if (success) {
          // Refresh both lists
          await loadAllMedicines();
          await loadTodaysMedicines();
          
          Get.snackbar(
            'Success',
            '${medicine.medicineName} deleted successfully!',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          Get.snackbar(
            'Error',
            'Failed to delete ${medicine.medicineName}',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete medicine: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Search medicines
  void searchMedicines(String query) {
    searchQuery.value = query;
  }

  /// Filter medicines based on search query
  void _filterMedicines() {
    if (searchQuery.value.isEmpty) {
      filteredMedicines.assignAll(allMedicines);
    } else {
      filteredMedicines.assignAll(allMedicines.where((medicine) {
        return medicine.medicineName
            .toLowerCase()
            .contains(searchQuery.value.toLowerCase()) ||
            medicine.dosage
            .toLowerCase()
            .contains(searchQuery.value.toLowerCase()) ||
            medicine.frequency
            .toLowerCase()
            .contains(searchQuery.value.toLowerCase());
      }));
    }
  }

  /// Clear search
  void clearSearch() {
    searchQuery.value = '';
  }

  /// Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([
      loadAllMedicines(),
      loadTodaysMedicines(),
    ]);
  }

  /// Get medicines count
  int get medicinesCount => allMedicines.length;
  int get todaysMedicinesCount => todaysMedicines.length;

  /// Check if medicines are empty
  bool get hasMedicines => allMedicines.isNotEmpty;
  bool get hasTodaysMedicines => todaysMedicines.isNotEmpty;
  
  /// Schedule notifications for today's medicines
  void _scheduleNotificationsForTodaysMedicines(List<MedicineModel> medicines) async {
    try {
      for (final medicine in medicines) {
        // Check if this medicine should have a notification today
        final now = DateTime.now();
        final medicineTime = medicine.startDate;
        
        // Create today's notification time
        final todayNotificationTime = DateTime(
          now.year,
          now.month,
          now.day,
          medicineTime.hour,
          medicineTime.minute,
        );
        
        // Only schedule if the notification time hasn't passed today
        if (todayNotificationTime.isAfter(now)) {
          await notificationController.scheduleNotificationForMedicine(medicine);
        }
      }
      
      if (medicines.isNotEmpty) {
        print('✅ Scheduled notifications for ${medicines.length} medicines today');
      }
    } catch (e) {
      print('⚠️ Error scheduling notifications for today\'s medicines: $e');
    }
  }
  
  /// Get detailed info about today's medicines for debugging
  void logTodaysMedicinesInfo() {
    print('\n📊 === TODAY\'S MEDICINES DEBUG INFO ===');
    print('Total medicines today: ${todaysMedicines.length}');
    
    for (int i = 0; i < todaysMedicines.length; i++) {
      final medicine = todaysMedicines[i];
      print('${i + 1}. ${medicine.medicineName}');
      print('   Dosage: ${medicine.dosage}');
      print('   Frequency: ${medicine.frequency}');
      print('   Reminder Time: ${medicine.startDate}');
      print('   End Date: ${medicine.endDate ?? "No end date"}');
      print('   Notes: ${medicine.notes ?? "No notes"}');
      print('');
    }
    
    print('=== END DEBUG INFO ===\n');
  }
}
