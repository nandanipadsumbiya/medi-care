import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../database/database_helper.dart';
import '../models/feedback_model.dart';
import '../controller/main_controller.dart';

class FeedbackController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  // Observable lists
  var allFeedback = <FeedbackModel>[].obs;
  var filteredFeedback = <FeedbackModel>[].obs;
  
  // Loading and UI states
  var isLoading = false.obs;
  var isSubmitting = false.obs;
  
  // Filter states
  var selectedType = 'All'.obs;
  var selectedStatus = 'All'.obs;
  var searchQuery = ''.obs;
  
  // Statistics
  var feedbackStats = <String, dynamic>{}.obs;
  
  // Feedback types for filtering
  final List<String> feedbackTypes = [
    'All',
    'General',
    'Bug Report',
    'Feature Request',
    'App Performance',
    'User Experience',
    'Other'
  ];
  
  final List<String> statusOptions = [
    'All',
    'Pending',
    'Resolved'
  ];

  @override
  void onInit() {
    super.onInit();
    loadAllFeedback();
    loadFeedbackStats();
  }

  // Submit new feedback
  Future<bool> submitFeedback({
    required String name,
    required String email,
    required String feedbackType,
    required String message,
  }) async {
    try {
      isSubmitting.value = true;
      
      // Get current user if logged in
      final mainController = Get.find<MainController>();
      final currentUser = mainController.getCurrentUser();
      
      final feedback = FeedbackModel(
        userId: currentUser?.id,
        name: name.trim(),
        email: email.trim(),
        feedbackType: feedbackType,
        message: message.trim(),
        createdAt: DateTime.now(),
      );
      
      final feedbackId = await _dbHelper.addFeedback(feedback);
      
      if (feedbackId > 0) {
        // Refresh the feedback list
        await loadAllFeedback();
        await loadFeedbackStats();
        
        Get.snackbar(
          'Success',
          'Your feedback has been submitted successfully! Thank you for helping us improve.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF38A169),
          colorText: const Color(0xFFFFFFFF),
          duration: const Duration(seconds: 4),
        );
        
        return true;
      } else {
        throw Exception('Failed to save feedback');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to submit feedback. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53E3E),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 3),
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  // Load all feedback
  Future<void> loadAllFeedback() async {
    try {
      isLoading.value = true;
      final feedback = await _dbHelper.getAllFeedback();
      allFeedback.assignAll(feedback);
      applyFilters();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load feedback data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53E3E),
        colorText: const Color(0xFFFFFFFF),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Load feedback statistics
  Future<void> loadFeedbackStats() async {
    try {
      final stats = await _dbHelper.getFeedbackStats();
      feedbackStats.assignAll(stats);
    } catch (e) {
      print('Error loading feedback stats: $e');
    }
  }

  // Apply filters to feedback list
  void applyFilters() {
    var filtered = allFeedback.where((feedback) {
      // Type filter
      if (selectedType.value != 'All' && 
          feedback.feedbackType != selectedType.value) {
        return false;
      }
      
      // Status filter
      if (selectedStatus.value != 'All') {
        bool isResolved = selectedStatus.value == 'Resolved';
        if (feedback.isResolved != isResolved) {
          return false;
        }
      }
      
      // Search filter
      if (searchQuery.value.isNotEmpty) {
        String query = searchQuery.value.toLowerCase();
        return feedback.name.toLowerCase().contains(query) ||
               feedback.email.toLowerCase().contains(query) ||
               feedback.message.toLowerCase().contains(query) ||
               feedback.feedbackType.toLowerCase().contains(query);
      }
      
      return true;
    }).toList();
    
    filteredFeedback.assignAll(filtered);
  }

  // Filter by type
  void filterByType(String type) {
    selectedType.value = type;
    applyFilters();
  }

  // Filter by status
  void filterByStatus(String status) {
    selectedStatus.value = status;
    applyFilters();
  }

  // Search feedback
  void searchFeedback(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  // Clear all filters
  void clearFilters() {
    selectedType.value = 'All';
    selectedStatus.value = 'All';
    searchQuery.value = '';
    applyFilters();
  }

  // Update feedback status
  Future<bool> updateFeedbackStatus(int feedbackId, bool isResolved) async {
    try {
      final success = await _dbHelper.updateFeedbackStatus(feedbackId, isResolved);
      if (success) {
        // Update local list
        final index = allFeedback.indexWhere((f) => f.id == feedbackId);
        if (index != -1) {
          allFeedback[index] = allFeedback[index].copyWith(isResolved: isResolved);
          applyFilters();
          await loadFeedbackStats();
        }
        
        Get.snackbar(
          'Success',
          'Feedback status updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF38A169),
          colorText: const Color(0xFFFFFFFF),
        );
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update feedback status',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53E3E),
        colorText: const Color(0xFFFFFFFF),
      );
      return false;
    }
  }

  // Delete feedback
  Future<bool> deleteFeedback(int feedbackId) async {
    try {
      final success = await _dbHelper.deleteFeedback(feedbackId);
      if (success) {
        allFeedback.removeWhere((f) => f.id == feedbackId);
        applyFilters();
        await loadFeedbackStats();
        
        Get.snackbar(
          'Success',
          'Feedback deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF38A169),
          colorText: const Color(0xFFFFFFFF),
        );
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete feedback',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53E3E),
        colorText: const Color(0xFFFFFFFF),
      );
      return false;
    }
  }

  // Get feedback by user
  Future<List<FeedbackModel>> getUserFeedback(int userId) async {
    try {
      return await _dbHelper.getFeedbackByUser(userId);
    } catch (e) {
      print('Error getting user feedback: $e');
      return [];
    }
  }

  // Refresh all data
  Future<void> refreshData() async {
    await Future.wait([
      loadAllFeedback(),
      loadFeedbackStats(),
    ]);
  }

  // Get feedback count by type
  int getFeedbackCountByType(String type) {
    if (type == 'All') {
      return allFeedback.length;
    }
    return allFeedback.where((f) => f.feedbackType == type).length;
  }

  // Get feedback count by status
  int getFeedbackCountByStatus(String status) {
    if (status == 'All') {
      return allFeedback.length;
    }
    bool isResolved = status == 'Resolved';
    return allFeedback.where((f) => f.isResolved == isResolved).length;
  }

  // Export feedback data (for future use)
  Map<String, dynamic> exportFeedbackData() {
    return {
      'feedback': allFeedback.map((f) => f.toMap()).toList(),
      'stats': feedbackStats.value,
      'exportDate': DateTime.now().toIso8601String(),
    };
  }

  // Add sample feedback data for testing
  Future<void> addSampleFeedbackData() async {
    try {
      isLoading.value = true;
      
      // Sample feedback entries
      final sampleFeedbacks = [
        FeedbackModel(
          userId: null,
          name: 'John Doe',
          email: 'john.doe@example.com',
          feedbackType: 'Feature Request',
          message: 'Could you please add a dark mode theme? It would be great for nighttime usage.',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          isResolved: false,
        ),
        FeedbackModel(
          userId: null,
          name: 'Sarah Wilson',
          email: 'sarah.w@gmail.com',
          feedbackType: 'Bug Report',
          message: 'I noticed that the medication reminder notifications sometimes don\'t work properly on weekends.',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          isResolved: true,
        ),
        FeedbackModel(
          userId: null,
          name: 'Mike Chen',
          email: 'mike.chen@outlook.com',
          feedbackType: 'User Experience',
          message: 'The app is fantastic! The interface is very user-friendly and helps me keep track of my medications easily.',
          createdAt: DateTime.now().subtract(const Duration(hours: 6)),
          isResolved: false,
        ),
        FeedbackModel(
          userId: null,
          name: 'Emma Johnson',
          email: 'emma.j@yahoo.com',
          feedbackType: 'App Performance',
          message: 'The app loads a bit slowly on startup. Could this be optimized?',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          isResolved: false,
        ),
        FeedbackModel(
          userId: null,
          name: 'David Brown',
          email: 'david.brown@email.com',
          feedbackType: 'General',
          message: 'Great app overall! Would love to see more customization options for reminder sounds.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
          isResolved: false,
        ),
      ];
      
      // Add each sample feedback to database
      for (final feedback in sampleFeedbacks) {
        await _dbHelper.addFeedback(feedback);
      }
      
      // Refresh data to show new entries
      await loadAllFeedback();
      await loadFeedbackStats();
      
      Get.snackbar(
        'Success',
        'Sample feedback data added successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF38A169),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 3),
      );
      
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add sample feedback data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53E3E),
        colorText: const Color(0xFFFFFFFF),
      );
    } finally {
      isLoading.value = false;
    }
  }
}
