import 'package:get/get.dart';
import '../screens/login_page.dart';
import '../screens/signup_page.dart';
import '../screens/main_screen.dart';
import '../screens/addMedicinePage.dart';
import '../screens/edit_profile_page.dart';
import '../controller/main_controller.dart';
import '../controller/medicines_controller.dart';
import '../controller/profile_controller.dart';
import '../models/user_model.dart';

class AppRoutes {
  // Route names
  static const String login = '/login';
  static const String signup = '/signup';
  static const String main = '/main';
  static const String addMedicine = '/add-medicine';
  static const String editProfile = '/edit-profile';

  // Routes configuration
  static List<GetPage> routes = [
    GetPage(
      name: login,
      page: () =>LoginPage(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: signup,
      page: () => const SignupPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: main,
      page: () {
        // Get user from arguments
        final user = Get.arguments as UserModel?;
        if (user == null) {
          // If no user provided, redirect to login
          Get.offAllNamed(login);
          return LoginPage();
        }
        return MainScreen(user: user);
      },
      binding: MainBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: addMedicine,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final userId = args?['userId'] as int;
        final existingMedicine = args?['existingMedicine'];
        
        return AddMedicinePage(
          userId: userId,
          existingMedicine: existingMedicine,
        );
      },
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: editProfile,
      page: () {
        final user = Get.arguments as UserModel;
        return EditProfilePage(user: user);
      },
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}

// Main app binding - initializes all core controllers
class MainBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize controllers in order of dependency
    Get.lazyPut<MainController>(() => MainController(), fenix: true);
    Get.lazyPut<MedicinesController>(() => MedicinesController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
  }
}
