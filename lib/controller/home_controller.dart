
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../models/medicine_model.dart';
import '../database/database_helper.dart';

class HomeController extends GetxController {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // Navigation
  var selectedIndex = 0.obs;

  // Current logged-in user
  var currentUser = Rxn<UserModel>();

  // Today's medicines
  var todaysMedicines = <MedicineModel>[].obs;
  var isLoadingTodaysMedicines = false.obs;

  // All medicines
  var allMedicines = <MedicineModel>[].obs;
  var isLoadingAllMedicines = false.obs;

  @override
  void onInit() {
    super.onInit();
    // If user is already set before controller init
    if (currentUser.value != null) {
      loadTodaysMedicines();
      loadAllMedicines();
    }
  }

  /// Set the current user and load their medicines
  void setUser(UserModel user) {
    currentUser.value = user;
    loadTodaysMedicines();
    loadAllMedicines();
  }

  /// Handle bottom navigation
  void onItemTapped(int index) {
    selectedIndex.value = index;
  }

  /// Load today's medicines for the current user
  Future<void> loadTodaysMedicines() async {
    if (currentUser.value == null) return;

    try {
      isLoadingTodaysMedicines.value = true;
      final medicines =
      await _databaseHelper.getTodaysMedicines(currentUser.value!.id);
      todaysMedicines.value = medicines;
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

  /// Load all medicines for the current user
  Future<void> loadAllMedicines() async {
    if (currentUser.value == null) return;

    try {
      isLoadingAllMedicines.value = true;
      final medicines =
      await _databaseHelper.getAllMedicines(currentUser.value!.id);
      allMedicines.value = medicines;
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

  /// Navigation helper methods (optional)
  void navigateToAddMedicine() {
    Get.toNamed('/add-medicine');
  }

  void navigateToSetReminder() {
    Get.toNamed('/set-reminder');
  }

  void navigateToHistory() {
    Get.toNamed('/history');
  }

  void navigateToReports() {
    Get.toNamed('/reports');
  }
}