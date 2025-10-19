import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/medicines_controller.dart';
import '../controller/main_controller.dart';
import '../controller/notification_controller.dart';
import '../controller/profile_controller.dart';
import '../services/clock_reminder_service.dart';
import '../database/database_helper.dart';
import '../models/medicine_model.dart';
import '../utils/notification_debug.dart';
import 'addMedicinePage.dart';
import 'addMedicinePage.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final MainController mainController = Get.find<MainController>();
    final MedicinesController medicinesController = Get.find<MedicinesController>();
    final ProfileController profileController = Get.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "MediCare",
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              if (value == 'logout') {
                mainController.logout();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text("Logout"),
                  ],
                ),
              )
            ],
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await medicinesController.refreshAll();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Welcome Card
            Obx(() {
              final user = mainController.currentUser.value;
              if (user == null) return const SizedBox.shrink();

              return AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4A90E2), Color(0xFF6BCB77)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Welcome back,",
                      style: TextStyle(color: Colors.white, fontSize: 22),
                    ),
                    Hero(
                      tag: user.fullName,
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          user.fullName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const AnimatedOpacity(
                      duration: Duration(milliseconds: 800),
                      opacity: 1,
                      child: Text(
                        "Stay healthy, take your medicines on time!",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 20),

            // Today's Medicines Section
            const Text(
              "Today's Medicines",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Obx(() {
              if (medicinesController.isLoadingTodaysMedicines.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (medicinesController.todaysMedicines.isEmpty) {
                return Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  color: Colors.white,
                  child: const Padding(
                    padding: EdgeInsets.all(22),
                    child: Column(
                      children: [
                        Icon(
                          Icons.medication_outlined,
                          size: 65,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          "No medicines scheduled for today",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: medicinesController.todaysMedicines.length,
                itemBuilder: (context, index) {
                  final med = medicinesController.todaysMedicines[index];

                  return TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 700 + (index * 150)),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, (1 - value) * 20),
                          child: child,
                        ),
                      );
                    },
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 8,
                      shadowColor: Colors.blueAccent.withOpacity(0.25),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            colors: [
                              Colors.white,
                              Colors.blueAccent.withOpacity(0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.blueAccent.withOpacity(0.15),
                              child: const Icon(
                                Icons.medication,
                                color: Colors.blueAccent,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    med.medicineName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 23,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "${med.dosage} • ${med.frequency}",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        size: 15,
                                        color: Colors.blueAccent,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        DateFormat.jm().format(med.startDate),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.blueAccent,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }),

            const SizedBox(height: 20),

            Obx(() {
              return Row(
                children: [
                  Expanded(

                    child: _buildStatCard(
                      "Total Medicines",
                      profileController.totalMedicines.value.toString(),
                      Icons.medication,
                      Colors.blue,

                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      "Today's Medicines",
                      profileController.todaysMedicines.value.toString(),
                      Icons.schedule,
                      Colors.orange,
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 20),

            // Quick Actions Section
            const Text(
              "Quick Actions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              children: [
                _buildActionCard(
                  Icons.add_circle_outline,
                  "Add Medicine",
                  Colors.blueAccent,
                  () {
                    final user = mainController.getCurrentUser();
                    if (user != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddMedicinePage(userId: user.id),
                        ),
                      ).then((_) {
                        // Refresh medicines after adding new one
                        medicinesController.refreshAll();
                      });
                    }
                  },
                ),
                _buildActionCard(
                  Icons.medication,
                  "View Medicines",
                  Colors.green,
                  () => mainController.navigateToTab(1),
                ),
                _buildActionCard(
                  Icons.bug_report,
                  "Debug Notifications",
                  Colors.purple,
                  () {
                    _showNotificationDebugDialog();
                  },
                ),
                _buildActionCard(
                  Icons.person,
                  "View Profile",
                  Colors.teal,
                  () => mainController.navigateToTab(4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildActionCard(
    IconData icon,
    String title,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 3000),
      tween: Tween(begin: 0.8, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        elevation: 5,
        shadowColor: iconColor.withOpacity(0.3),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: iconColor),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Show comprehensive notification debug dialog
  void _showNotificationDebugDialog() {
    final medicinesController = Get.find<MedicinesController>();
    final notificationController = Get.find<NotificationController>();
    final clockReminderService = Get.find<ClockReminderService>();
    
    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.bug_report, color: Colors.purple),
            SizedBox(width: 8),
            Text('Notification Debug'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Debug Actions:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            
            // Show Today's Medicines Info
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  medicinesController.logTodaysMedicinesInfo();
                  Get.snackbar(
                    'Debug',
                    'Today\'s medicines info logged to console',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.blue,
                    colorText: Colors.white,
                  );
                },
                icon: const Icon(Icons.list_alt),
                label: const Text('Log Today\'s Medicines'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Test Immediate Notification
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  notificationController.testNotification();
                  Get.back();
                },
                icon: const Icon(Icons.notifications),
                label: const Text('Test Notification'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Run System Diagnostics
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.back();
                  NotificationDebugHelper.runDiagnostics();
                  Get.snackbar(
                    'Diagnostics',
                    'Check console/logs for detailed results',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.orange,
                    colorText: Colors.white,
                  );
                },
                icon: const Icon(Icons.search),
                label: const Text('Run Diagnostics'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Refresh Today's Medicine Notifications
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    await medicinesController.loadTodaysMedicines();
                    Get.snackbar(
                      'Success',
                      'Refreshed today\'s medicine notifications',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                    );
                  } catch (e) {
                    Get.snackbar(
                      'Error',
                      'Failed to refresh: $e',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Notifications'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Clock Reminder Info
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final debugInfo = clockReminderService.getDebugInfo();
                  Get.snackbar(
                    'Clock Reminder Status',
                    'Active: ${debugInfo['isActive']}\nSent Today: ${debugInfo['sentNotificationsToday']}',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.purple,
                    colorText: Colors.white,
                    duration: const Duration(seconds: 5),
                  );
                },
                icon: const Icon(Icons.access_time),
                label: const Text('Clock Reminder Status'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Quick Test Medicine (for clock reminder testing)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await _addTestMedicine();
                  Get.back();
                },
                icon: const Icon(Icons.science),
                label: const Text('Add Test Medicine (+1min)'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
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
  
  /// Add a test medicine with current time + 1 minute for testing clock reminders
  Future<void> _addTestMedicine() async {
    try {
      final mainController = Get.find<MainController>();
      final medicinesController = Get.find<MedicinesController>();
      final currentUser = mainController.getCurrentUser();
      
      if (currentUser == null) {
        Get.snackbar('Error', 'No user logged in');
        return;
      }
      
      // Create test medicine with time 1 minute from now
      final testTime = DateTime.now().add(const Duration(minutes: 1));
      
      final testMedicine = MedicineModel(
        userId: currentUser.id,
        medicineName: 'Test Medicine',
        dosage: '1 tablet',
        frequency: 'Once (Test)',
        startDate: testTime,
        endDate: null,
        notes: 'Test medicine for clock reminder - will trigger at ${testTime.hour.toString().padLeft(2, '0')}:${testTime.minute.toString().padLeft(2, '0')}',
        createdAt: DateTime.now(),
      );
      
      final DatabaseHelper dbHelper = DatabaseHelper();
      final medicineId = await dbHelper.addMedicine(testMedicine);
      
      // Refresh medicines to show the new test medicine
      await medicinesController.refreshAll();
      
      Get.snackbar(
        '🧪 Test Medicine Added',
        'Test medicine will remind you at ${testTime.hour.toString().padLeft(2, '0')}:${testTime.minute.toString().padLeft(2, '0')} (1 minute from now)',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.deepPurple,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      
      print('🧪 Test medicine added with ID: $medicineId at time: $testTime');
      
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add test medicine: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
