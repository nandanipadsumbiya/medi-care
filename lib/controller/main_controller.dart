import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../screens/login_page.dart';
import 'medicines_controller.dart';
import 'profile_controller.dart';

class MainController extends GetxController {
  // Bottom Navigation
  var selectedIndex = 0.obs;

  // Current logged-in user (global app state)
  var currentUser = Rxn<UserModel>();

  // App loading states
  var isAppLoading = false.obs;

  // Initialize any global app state here

  /// Set the current user for the entire app
  void setCurrentUser(UserModel user) {
    currentUser.value = user;
    
    // Trigger other controllers to refresh their data
    try {
      // Initialize medicines data
      final medicinesController = Get.find<MedicinesController>();
      medicinesController.refreshAll();
      
      // Initialize profile data
      final profileController = Get.find<ProfileController>();
      profileController.refreshProfile();
    } catch (e) {
      // Controllers might not be initialized yet, that's okay
    }
  }

  /// Handle bottom navigation tap
  void onBottomNavTap(int index) {
    selectedIndex.value = index;
  }

  /// Logout functionality
  void logout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              // Clear user data
              currentUser.value = null;
              selectedIndex.value = 0;
              
              // Navigate to login page and clear all previous routes
              Get.offAll(() => LoginPage());
              
              // Show logout success message
              Get.snackbar(
                'Success',
                'Logged out successfully!',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Navigate to specific tab
  void navigateToTab(int index) {
    selectedIndex.value = index;
  }

  /// Get current user safely
  UserModel? getCurrentUser() {
    return currentUser.value;
  }

  /// Check if user is logged in
  bool get isLoggedIn => currentUser.value != null;
}
