class AiQuery {
  final String queryId;
  final String userId;
  final String userQuestion;
  final String? predictedCategory;
  final List<String> suggestedDocuments;
  final String aiResponse;
  final double confidenceScore;
  final String language;
  final DateTime queryTime;

  AiQuery({
    required this.queryId,
    required this.userId,
    required this.userQuestion,
    this.predictedCategory,
    required this.suggestedDocuments,
    required this.aiResponse,
    required this.confidenceScore,
    required this.language,
    required this.queryTime,
  });

  factory AiQuery.fromJson(Map<String, dynamic> json) {
    return AiQuery(
      queryId: json['query_id'] as String,
      userId: json['user_id'] as String,
      userQuestion: json['user_question'] as String? ?? '',
      predictedCategory: json['predicted_category'] as String?,
      suggestedDocuments: json['suggested_documents'] != null
          ? List<String>.from(json['suggested_documents'] as List)
          : [],
      aiResponse: json['ai_response'] as String? ?? '',
      confidenceScore: (json['confidence_score'] as num? ?? 0.0).toDouble(),
      language: json['language'] as String? ?? 'en',
      queryTime: json['query_time'] != null ? DateTime.parse(json['query_time'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'query_id': queryId,
      'user_id': userId,
      'user_question': userQuestion,
      'predicted_category': predictedCategory,
      'suggested_documents': suggestedDocuments,
      'ai_response': aiResponse,
      'confidence_score': confidenceScore,
      'language': language,
      'query_time': queryTime.toIso8601String(),
    };
  }
}
