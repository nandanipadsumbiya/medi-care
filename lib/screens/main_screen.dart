import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/main_controller.dart';
import '../controller/medicines_controller.dart';
import '../controller/profile_controller.dart';
import '../controller/notification_controller.dart';
import '../services/notification_service.dart';
import '../models/user_model.dart';
import 'home_tab.dart';
import 'medicines_tab.dart';
import 'profile_tab.dart';
import 'feedback_tab.dart';
import 'about_tab.dart';

class MainScreen extends StatelessWidget {
  final UserModel user;

  const MainScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    // Initialize controllers
    final MainController mainController = Get.put(MainController());
    Get.put(MedicinesController());
    Get.put(ProfileController());
    
    // Notification services are already initialized in main.dart

    // Set the current user in main controller
    mainController.setCurrentUser(user);

    return Scaffold(
      body: Obx(() {
        switch (mainController.selectedIndex.value) {
          case 0:
            return const HomeTab();
          case 1:
            return const MedicinesTab();
          case 2:
            return const FeedbackTab();
          case 3:
            return const AboutTab();
          case 4:
            return const ProfileTab();
          default:
            return const HomeTab();
        }
      }),
      bottomNavigationBar: Obx(() => Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            currentIndex: mainController.selectedIndex.value,
            onTap: mainController.onBottomNavTap,
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFF4A90E2),
            unselectedItemColor: Colors.grey[400],
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            selectedFontSize: 12,
            unselectedFontSize: 11,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w400,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.home_outlined, size: 22),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.home, size: 22),
                ),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.medication_outlined, size: 22),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.medication, size: 22),
                ),
                label: "Medicines",
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.feedback_outlined, size: 22),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.feedback, size: 22),
                ),
                label: "Feedback",
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.info_outline, size: 22),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.info, size: 22),
                ),
                label: "About",
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.person_outline, size: 22),
                ),
                activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.person, size: 22),
                ),
                label: "Profile",
              ),
            ],
          ),
        ),
      )),
    );
  }
}
