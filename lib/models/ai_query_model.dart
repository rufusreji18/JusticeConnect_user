class AIQueryModel {
  final String id;
  final String userId;
  final String question;
  final String? category;
  final String response;
  final DateTime? createdAt;

  AIQueryModel({
    required this.id,
    required this.userId,
    required this.question,
    this.category,
    required this.response,
    this.createdAt,
  });

  factory AIQueryModel.fromJson(Map<String, dynamic> json) {
    return AIQueryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      question: json['question'] as String,
      category: json['category'] as String?,
      response: json['response'] as String,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'question': question,
      'category': category,
      'response': response,
    };
  }
}
