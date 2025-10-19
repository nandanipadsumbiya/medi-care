import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../controller/main_controller.dart';
import '../controller/medicines_controller.dart';
import '../controller/notification_controller.dart';
import '../database/database_helper.dart';
import '../models/medicine_model.dart';
import '../models/user_model.dart';

class AddMedicinePage extends StatefulWidget {
  final int userId;
  final MedicineModel? existingMedicine;

  const AddMedicinePage({super.key, required this.userId, this.existingMedicine});

  @override
  State<AddMedicinePage> createState() => _AddMedicinePageState();
}

class _AddMedicinePageState extends State<AddMedicinePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _frequencyController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  TimeOfDay? _timeOfDay;

  final MainController _mainController = Get.find<MainController>();
  final MedicinesController _medicinesController = Get.find<MedicinesController>();
  final NotificationController _notificationController = Get.find<NotificationController>();
  late UserModel _currentUser;

  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotifications();

    _currentUser = _mainController.getCurrentUser() ?? UserModel(
      id: widget.userId,
      username: '',
      email: '',
      fullName: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (widget.existingMedicine != null) {
      final med = widget.existingMedicine!;
      _nameController.text = med.medicineName;
      _dosageController.text = med.dosage;
      _frequencyController.text = med.frequency;
      _notesController.text = med.notes ?? '';
      _startDate = med.startDate;
      _endDate = med.endDate;
      _timeOfDay = TimeOfDay(hour: med.startDate.hour, minute: med.startDate.minute);
    }
  }

  Future<void> _initNotifications() async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
    InitializationSettings(android: androidSettings);
    await flutterLocalNotificationsPlugin.initialize(settings);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _frequencyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) {
      Get.snackbar(
        "Validation Error",
        "Please correct the errors in the form",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_startDate == null) {
      Get.snackbar(
        "Missing Date",
        "Please select a start date",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_timeOfDay == null) {
      Get.snackbar(
        "Missing Time",
        "Please select a reminder time",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      // Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);

      final fullDateTime = DateTime(
        _startDate!.year,
        _startDate!.month,
        _startDate!.day,
        _timeOfDay!.hour,
        _timeOfDay!.minute,
      );

      final dbHelper = DatabaseHelper();

      if (widget.existingMedicine != null) {
        // ---------------- UPDATE MEDICINE ----------------
        final updatedMedicine = widget.existingMedicine!.copyWith(
          medicineName: _nameController.text.trim(),
          dosage: _dosageController.text.trim(),
          frequency: _frequencyController.text.trim(),
          startDate: fullDateTime,
          endDate: _endDate,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );

        await dbHelper.updateMedicine(updatedMedicine);

        // Cancel old notification safely
        if (widget.existingMedicine!.id != null) {
          await _notificationController.cancelNotificationForMedicine(widget.existingMedicine!.id!);
        }

        await _notificationController.scheduleNotificationForMedicine(updatedMedicine);

      } else {
        // ---------------- ADD NEW MEDICINE ----------------
        final newMedicine = MedicineModel(
          userId: _currentUser.id,
          medicineName: _nameController.text.trim(),
          dosage: _dosageController.text.trim(),
          frequency: _frequencyController.text.trim(),
          startDate: fullDateTime,
          endDate: _endDate,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          createdAt: DateTime.now(),
        );

        // Add medicine and get the inserted ID
        final insertedId = await dbHelper.addMedicine(newMedicine);

        final medicineWithId = newMedicine.copyWith(id: insertedId);

        await _notificationController.scheduleNotificationForMedicine(medicineWithId);
      }

      await _medicinesController.refreshAll();

      // Navigate back to medicines tab and show success message
      Get.back(); // Go back to previous screen
      _mainController.navigateToTab(1); // Navigate to medicines tab
      
      Get.snackbar(
        "Success",
        widget.existingMedicine != null
            ? "Medicine updated successfully!"
            : "Medicine added successfully!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Get.snackbar(
      //   "Success",
      //   widget.existingMedicine != null
      //       ? "Medicine updated successfully!"
      //       : "Medicine added successfully!",
      //   snackPo
      //   69sition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.green,
      //   colorText: Colors.white,
      //   duration: const Duration(seconds: 3),
      // );
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      // Get.snackbar(
      //   "Error",
      //   "Failed to save medicine: ${e.toString()}",
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      //   duration: const Duration(seconds: 4),
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingMedicine != null ? "Edit Medicine" : "Add Medicine",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                elevation: 10,
                shadowColor: Colors.blueAccent.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: Colors.blueAccent.withOpacity(0.6),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 45,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                        gradient: LinearGradient(
                          colors: [Colors.blueAccent, Colors.lightBlueAccent],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          "Medicine Details",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: "Medicine Name",
                              prefixIcon: Icon(Icons.medication),
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) => val!.isEmpty ? "Enter medicine name" : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _dosageController,
                            decoration: const InputDecoration(
                              labelText: "Dosage (e.g., 2 tablets, 5ml)",
                              prefixIcon: Icon(Icons.format_list_numbered),
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) =>
                            val == null || val.isEmpty ? "Enter dosage" : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _frequencyController,
                            decoration: const InputDecoration(
                              labelText: "Frequency (e.g., 2 times/day)",
                              prefixIcon: Icon(Icons.repeat),
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) =>
                            val == null || val.isEmpty ? "Enter frequency" : null,
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.calendar_today,
                                color: _startDate == null ? Colors.red : null),
                            title: Text(
                              _startDate == null
                                  ? "Select Start Date *"
                                  : DateFormat.yMMMd().format(_startDate!),
                              style: TextStyle(
                                color: _startDate == null ? Colors.red : null,
                              ),
                            ),
                            trailing: const Icon(Icons.edit_calendar),
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: _startDate ?? DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) setState(() => _startDate = picked);
                            },
                          ),
                          const Divider(),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.event_busy),
                            title: Text(
                              _endDate == null
                                  ? "Select End Date (Optional)"
                                  : DateFormat.yMMMd().format(_endDate!),
                            ),
                            trailing: const Icon(Icons.edit_calendar),
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: _endDate ?? DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) setState(() => _endDate = picked);
                            },
                          ),
                          const Divider(),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.access_time,
                                color: _timeOfDay == null ? Colors.red : null),
                            title: Text(
                              _timeOfDay == null
                                  ? "Select Reminder Time *"
                                  : _timeOfDay!.format(context),
                              style: TextStyle(
                                color: _timeOfDay == null ? Colors.red : null,
                              ),
                            ),
                            trailing: const Icon(Icons.alarm),
                            onTap: () async {
                              TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime: _timeOfDay ?? TimeOfDay.now(),
                              );
                              if (picked != null) setState(() => _timeOfDay = picked);
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _notesController,
                            decoration: const InputDecoration(
                              labelText: "Notes",
                              prefixIcon: Icon(Icons.notes),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(
                    widget.existingMedicine != null
                        ? "Update Medicine"
                        : "Save & Set Reminder",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 5,
                  ),
                  onPressed: _saveMedicine,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
