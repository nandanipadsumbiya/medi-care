import 'package:get/get.dart';
import 'controller/feedback_controller.dart';

// This is a helper function to add sample feedback data
// You can call this from anywhere in the app or during development
Future<void> addTestFeedbackData() async {
  try {
    // Get or create feedback controller
    final feedbackController = Get.isRegistered<FeedbackController>() 
        ? Get.find<FeedbackController>()
        : Get.put(FeedbackController());
    
    // Add sample data
    await feedbackController.addSampleFeedbackData();
    
    print('✅ Sample feedback data added successfully!');
  } catch (e) {
    print('❌ Error adding sample feedback data: $e');
  }
}
