class FeedbackModel {
  final int? id;
  final int? userId; // Optional - if user is logged in
  final String name;
  final String email;
  final String feedbackType;
  final String message;
  final DateTime createdAt;
  final bool isResolved;

  FeedbackModel({
    this.id,
    this.userId,
    required this.name,
    required this.email,
    required this.feedbackType,
    required this.message,
    required this.createdAt,
    this.isResolved = false,
  });

  // Convert from Map to FeedbackModel
  factory FeedbackModel.fromMap(Map<String, dynamic> map) {
    return FeedbackModel(
      id: map['id']?.toInt(),
      userId: map['user_id']?.toInt(),
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      feedbackType: map['feedback_type'] ?? '',
      message: map['message'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
      isResolved: map['is_resolved'] == 1,
    );
  }

  // Convert from FeedbackModel to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'email': email,
      'feedback_type': feedbackType,
      'message': message,
      'created_at': createdAt.toIso8601String(),
      'is_resolved': isResolved ? 1 : 0,
    };
  }

  // Create a copy with updated values
  FeedbackModel copyWith({
    int? id,
    int? userId,
    String? name,
    String? email,
    String? feedbackType,
    String? message,
    DateTime? createdAt,
    bool? isResolved,
  }) {
    return FeedbackModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      feedbackType: feedbackType ?? this.feedbackType,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isResolved: isResolved ?? this.isResolved,
    );
  }

  @override
  String toString() {
    return 'FeedbackModel{id: $id, userId: $userId, name: $name, email: $email, feedbackType: $feedbackType, message: $message, createdAt: $createdAt, isResolved: $isResolved}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeedbackModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          name == other.name &&
          email == other.email &&
          feedbackType == other.feedbackType &&
          message == other.message &&
          createdAt == other.createdAt &&
          isResolved == other.isResolved;

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      name.hashCode ^
      email.hashCode ^
      feedbackType.hashCode ^
      message.hashCode ^
      createdAt.hashCode ^
      isResolved.hashCode;

  // Helper methods for display
  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  String get formattedDateTime {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} at ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  String get statusText {
    return isResolved ? 'Resolved' : 'Pending';
  }

  // Get appropriate color for feedback type
  static int getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'bug report':
        return 0xFFE53E3E; // Red
      case 'feature request':
        return 0xFF3182CE; // Blue
      case 'general':
        return 0xFF38A169; // Green
      case 'app performance':
        return 0xFFD69E2E; // Orange
      case 'user experience':
        return 0xFF805AD5; // Purple
      default:
        return 0xFF718096; // Gray
    }
  }

  // Get appropriate icon for feedback type
  static int getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'bug report':
        return 0xe1e5; // bug_report
      case 'feature request':
        return 0xe89c; // lightbulb_outline
      case 'general':
        return 0xe0cb; // chat_bubble_outline
      case 'app performance':
        return 0xe8e4; // speed
      case 'user experience':
        return 0xe8a3; // thumb_up_outlined
      default:
        return 0xe0cb; // chat_bubble_outline
    }
  }
}
