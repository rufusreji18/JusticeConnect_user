class FeedbackModel {
  final String id;
  final String userId;
  final String lawyerId;
  final String? appointmentId;
  final int rating;
  final String? comment;
  final DateTime? createdAt;

  FeedbackModel({
    required this.id,
    required this.userId,
    required this.lawyerId,
    this.appointmentId,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      lawyerId: json['lawyer_id'] as String,
      appointmentId: json['appointment_id'] as String?,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'lawyer_id': lawyerId,
      'appointment_id': appointmentId,
      'rating': rating,
      'comment': comment,
    };
  }
}
