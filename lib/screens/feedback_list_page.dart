import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animate_do/animate_do.dart';
import '../controller/feedback_controller.dart';
import '../models/feedback_model.dart';

class FeedbackListPage extends StatelessWidget {
  const FeedbackListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final FeedbackController feedbackController = Get.put(FeedbackController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Enhanced App Bar
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Get.back(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 20),
              title: FadeInUp(
                child: const Text(
                  'All Feedback',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              background: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF667eea),
                          Color(0xFF764ba2),
                          Color(0xFF6BCB77),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                  ),
                  // Floating elements
                  Positioned(
                    top: 60,
                    right: 30,
                    child: FadeInDown(
                      delay: const Duration(milliseconds: 500),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 100,
                    left: 50,
                    child: FadeInDown(
                      delay: const Duration(milliseconds: 700),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  // Central icon
                  Center(
                    child: FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: Container(
                        margin: const EdgeInsets.only(top: 20),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.list_alt,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Statistics Cards
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: _buildStatsCards(feedbackController),
                  ),

                  const SizedBox(height: 20),

                  // Search and Filters
                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    child: _buildSearchAndFilters(feedbackController),
                  ),

                  const SizedBox(height: 20),

                  // Feedback List
                  FadeInUp(
                    delay: const Duration(milliseconds: 800),
                    child: _buildFeedbackList(feedbackController),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FadeInUp(
        delay: const Duration(milliseconds: 1000),
        child: FloatingActionButton.extended(
          onPressed: () => feedbackController.addSampleFeedbackData(),
          backgroundColor: const Color(0xFF667eea),
          label: Obx(() => feedbackController.isLoading.value 
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Add Sample Data',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              )
          ),
          icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildStatsCards(FeedbackController controller) {
    return Obx(() {
      final stats = controller.feedbackStats;
      return Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Total',
              stats['total']?.toString() ?? '0',
              Icons.feedback_outlined,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildStatCard(
              'Pending',
              stats['pending']?.toString() ?? '0',
              Icons.schedule,
              Colors.orange,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildStatCard(
              'Resolved',
              stats['resolved']?.toString() ?? '0',
              Icons.check_circle,
              Colors.green,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(FeedbackController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Search feedback...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            onChanged: controller.searchFeedback,
          ),
          
          const SizedBox(height: 16),
          
          // Filter Chips
          Row(
            children: [
              const Text(
                'Type: ',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Expanded(
                child: Obx(() => Wrap(
                  spacing: 8,
                  children: controller.feedbackTypes
                      .map((type) => FilterChip(
                            label: Text(
                              type,
                              style: TextStyle(
                                fontSize: 12,
                                color: controller.selectedType.value == type
                                    ? Colors.white
                                    : Colors.grey[700],
                              ),
                            ),
                            selected: controller.selectedType.value == type,
                            onSelected: (_) => controller.filterByType(type),
                            backgroundColor: Colors.grey[200],
                            selectedColor: const Color(0xFF667eea),
                          ))
                      .toList(),
                )),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              const Text(
                'Status: ',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Expanded(
                child: Obx(() => Wrap(
                  spacing: 8,
                  children: controller.statusOptions
                      .map((status) => FilterChip(
                            label: Text(
                              status,
                              style: TextStyle(
                                fontSize: 12,
                                color: controller.selectedStatus.value == status
                                    ? Colors.white
                                    : Colors.grey[700],
                              ),
                            ),
                            selected: controller.selectedStatus.value == status,
                            onSelected: (_) => controller.filterByStatus(status),
                            backgroundColor: Colors.grey[200],
                            selectedColor: Colors.orange,
                          ))
                      .toList(),
                )),
              ),
            ],
          ),
          
          if (controller.selectedType.value != 'All' || 
              controller.selectedStatus.value != 'All' ||
              controller.searchQuery.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TextButton.icon(
                onPressed: controller.clearFilters,
                icon: const Icon(Icons.clear),
                label: const Text('Clear Filters'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeedbackList(FeedbackController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }
      
      if (controller.filteredFeedback.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.feedback_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No feedback found',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try adjusting your filters or search terms',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        );
      }
      
      return Column(
        children: controller.filteredFeedback
            .asMap()
            .entries
            .map((entry) => FadeInUp(
                  delay: Duration(milliseconds: 300 + (entry.key * 100)),
                  child: _buildFeedbackCard(entry.value, controller),
                ))
            .toList(),
      );
    });
  }

  Widget _buildFeedbackCard(FeedbackModel feedback, FeedbackController controller) {
    final typeColor = Color(FeedbackModel.getTypeColor(feedback.feedbackType));
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: typeColor.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    IconData(
                      FeedbackModel.getTypeIcon(feedback.feedbackType),
                      fontFamily: 'MaterialIcons',
                    ),
                    color: typeColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feedback.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        feedback.email,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: feedback.isResolved 
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    feedback.statusText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: feedback.isResolved 
                          ? Colors.green 
                          : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Type and Date
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    feedback.feedbackType,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: typeColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  feedback.formattedDateTime,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Message
            Text(
              feedback.message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!feedback.isResolved)
                  TextButton.icon(
                    onPressed: () => controller.updateFeedbackStatus(
                      feedback.id!,
                      true,
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Mark Resolved'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.green,
                    ),
                  ),
                if (feedback.isResolved)
                  TextButton.icon(
                    onPressed: () => controller.updateFeedbackStatus(
                      feedback.id!,
                      false,
                    ),
                    icon: const Icon(Icons.schedule, size: 16),
                    label: const Text('Mark Pending'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.orange,
                    ),
                  ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _showDeleteConfirmation(
                    feedback,
                    controller,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
    FeedbackModel feedback,
    FeedbackController controller,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text('Delete Feedback'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete feedback from ${feedback.name}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteFeedback(feedback.id!);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
