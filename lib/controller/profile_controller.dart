import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../database/database_helper.dart';
import 'main_controller.dart';

class ProfileController extends GetxController {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // Get the main controller to access current user
  MainController get mainController => Get.find<MainController>();

  // Profile loading states
  var isUpdatingProfile = false.obs;

  // Profile statistics
  var totalMedicines = 0.obs;
  var todaysMedicines = 0.obs;
  var completedToday = 0.obs;

  @override
  void onInit() {
    super.onInit();
    if (mainController.isLoggedIn) {
      loadProfileStatistics();
    }
  }

  // Additional initialization if needed

  /// Get current user
  UserModel? get currentUser => mainController.getCurrentUser();

  /// Load profile statistics
  Future<void> loadProfileStatistics() async {
    final user = currentUser;
    if (user == null) return;

    try {
      // Load statistics from database
      final allMedicines = await _databaseHelper.getMedicinesByUserId(user.id);
      final todaysMedicinesList = await _databaseHelper.getTodaysMedicines(user.id);

      totalMedicines.value = allMedicines.length;
      todaysMedicines.value = todaysMedicinesList.length;
      // You can add more statistics here like completed medicines, etc.

    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load profile statistics: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Update user profile
  Future<bool> updateUserProfile({
    required String fullName,
    required String email,
    required String username,
  }) async {
    final user = currentUser;
    if (user == null) return false;

    try {
      isUpdatingProfile.value = true;

      // Create updated user model
      final updatedUser = UserModel(
        id: user.id,
        fullName: fullName,
        email: email,
        username: username,
        createdAt: user.createdAt,
        updatedAt: DateTime.now(),
      );

      // Update in database
      bool success = await _databaseHelper.updateUserProfile(
        userId: user.id,
        fullName: fullName,
        email: email,
      );
      
      if (success) {
        // Update the current user in main controller
        mainController.setCurrentUser(updatedUser);
        
        Get.snackbar(
          'Success',
          'Profile updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
        
        return true;
      } else {
        Get.snackbar(
          'Error',
          'Failed to update profile',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isUpdatingProfile.value = false;
    }
  }

  /// Navigate to edit profile
  void navigateToEditProfile() {
    Get.toNamed('/edit-profile');
  }

  /// Show notifications settings (placeholder)
  void showNotificationSettings() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Notification Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text('Notification settings will be available in the next update!'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Get.back(),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  /// Show privacy settings (placeholder)
  void showPrivacySettings() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Privacy & Security',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text('Privacy settings will be available in the next update!'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Get.back(),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  /// Show help and support (placeholder)
  void showHelpSupport() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Help & Support',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text('For support, please contact us at:'),
            const SizedBox(height: 10),
            const Text(
              'support@medicare.com',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Get.back(),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  /// Refresh profile data
  Future<void> refreshProfile() async {
    await loadProfileStatistics();
  }

  /// Logout user
  void logout() {
    mainController.logout();
  }
}
