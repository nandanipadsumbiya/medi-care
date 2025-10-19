import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/medicines_controller.dart';
import '../controller/main_controller.dart';
import '../database/database_helper.dart';
import 'addMedicinePage.dart';

class MedicinesTab extends StatelessWidget {
  const MedicinesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final MedicinesController medicinesController = Get.find<MedicinesController>();
    final MainController mainController = Get.find<MainController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text(
          "💊 My Medicines",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF4A90E2),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        actions: [
          Obx(() => Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                const Icon(Icons.medication, size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  "${medicinesController.medicinesCount}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search medicines...",
                prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
                suffixIcon: Obx(() => medicinesController.searchQuery.value.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: medicinesController.clearSearch,
                )
                    : const SizedBox.shrink()),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ),

          // 📋 Medicines List
          Expanded(
            child: RefreshIndicator(
              onRefresh: medicinesController.refreshAll,
              child: Obx(() {
                if (medicinesController.isLoadingAllMedicines.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final medicines = medicinesController.searchQuery.value.isEmpty
                    ? medicinesController.allMedicines
                    : medicinesController.filteredMedicines;

                if (medicines.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.medication_outlined,
                            size: 90, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          medicinesController.searchQuery.value.isEmpty
                              ? "No medicines added yet"
                              : "No medicines found",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (medicinesController.searchQuery.value.isEmpty)
                          Text(
                            "Tap the ➕ button to add your first medicine",
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: medicines.length,
                  itemBuilder: (context, index) {
                    final medicine = medicines[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 6,
                        shadowColor: Colors.black.withOpacity(0.15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with gradient
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                                gradient: LinearGradient(
                                  colors: [Color(0xFF4A90E2), Color(0xFF6BCB77)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: Colors.white24,
                                    child: Icon(Icons.medication, color: Colors.white),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          medicine.medicineName,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          medicine.dosage,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      _circleButton(
                                        icon: Icons.edit,
                                        color: Colors.white,
                                        bg: Colors.white24,
                                        onTap: () => _editMedicine(medicine, mainController),
                                      ),
                                      const SizedBox(width: 8),
                                      _circleButton(
                                        icon: Icons.delete,
                                        color: Colors.white,
                                        bg: Colors.redAccent,
                                        onTap: () => _deleteMedicine(medicine, medicinesController),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Medicine details
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _infoCard(Icons.access_time, 'Frequency',
                                            medicine.frequency, const Color(0xFF4A90E2)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _infoCard(
                                          Icons.schedule,
                                          'Time',
                                          DateFormat.jm().format(medicine.startDate),
                                          const Color(0xFF6BCB77),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _infoCard(
                                          Icons.calendar_today,
                                          'Start Date',
                                          DateFormat('MMM dd, yyyy').format(medicine.startDate),
                                          const Color(0xFFFF9800),
                                        ),
                                      ),
                                      if (medicine.endDate != null) ...[
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _infoCard(
                                            Icons.event_busy,
                                            'End Date',
                                            DateFormat('MMM dd, yyyy').format(medicine.endDate!),
                                            const Color(0xFFF44336),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (medicine.notes != null && medicine.notes!.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.amber.withOpacity(0.3),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Icon(Icons.note, color: Colors.amber[700], size: 20),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              medicine.notes!,
                                              style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),

      // ➕ Floating Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final user = mainController.getCurrentUser();
          if (user != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddMedicinePage(userId: user.id),
              ),
            ).then((_) => medicinesController.refreshAll());
          }
        },
        backgroundColor: const Color(0xFF4A90E2),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add Medicine"),
      ),
    );
  }

  Widget _circleButton({required IconData icon, required Color color, required Color bg, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(title,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ]),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
        ],
      ),
    );
  }

  void _editMedicine(medicine, MainController mainController) {
    final user = mainController.getCurrentUser();
    if (user != null) {
      Navigator.push(
        Get.context!,
        MaterialPageRoute(
          builder: (_) => AddMedicinePage(userId: user.id, existingMedicine: medicine),
        ),
      ).then((_) => Get.find<MedicinesController>().refreshAll());
    }
  }

  void _deleteMedicine(medicine, MedicinesController medicinesController) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 50),
            const SizedBox(height: 16),
            const Text("Delete Medicine?",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
            const SizedBox(height: 8),
            Text("Are you sure you want to delete this medicine?",
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[700])),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Get.back(),
                  child: const Text("Cancel"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    Get.back();
                    final dbHelper = DatabaseHelper();
                    await dbHelper.deleteMedicine(medicine.id!);
                    medicinesController.refreshAll();
                    Get.snackbar("Deleted", "${medicine.medicineName} removed",
                        backgroundColor: Colors.green, colorText: Colors.white)



                    ;
                  },
                  child: const Text("Delete"),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
