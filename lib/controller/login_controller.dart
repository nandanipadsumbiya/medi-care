import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import '../screens/main_screen.dart';

class LoginController extends GetxController with GetSingleTickerProviderStateMixin {
  // Form controllers
  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  // Reactive variables
  var isLoading = false.obs;
  var obscurePassword = true.obs;
  var rememberMe = false.obs;

  // Animation controller
  late AnimationController animationController;

  // Database helper
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();
  }

  @override
  void onClose() {
    animationController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Toggle remember me
  void toggleRememberMe() {
    rememberMe.value = !rememberMe.value;
  }

  /// Handle login process
  Future<void> handleLogin() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      final result = await _databaseHelper.loginUser(
        usernameOrEmail: usernameController.text.trim(),
        password: passwordController.text,
        email: '',
      );

      if (result['success']) {
        UserModel user = UserModel.fromMap(result['user']);
        
        // Show success message
        Get.snackbar(
          "Welcome!",
          "Login successful",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        // Navigate to main screen
        Get.offAll(() => MainScreen(user: user));
      } else {
        _showErrorMessage(result['message']);
      }
    } catch (e) {
      _showErrorMessage('Login failed. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Show error message
  void _showErrorMessage(String message) {
    Get.snackbar(
      "Login Error",
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  /// Navigate to signup page
  void navigateToSignup() {
    Get.toNamed('/signup');
  }

  /// Validate username/email
  String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter username or email';
    }
    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }
    return null;
  }

  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}
