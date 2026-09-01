class ComplaintModel {
  final String id;
  final String userId;
  final String complaintId;
  final String category;
  final String subject;
  final String description;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.complaintId,
    required this.category,
    required this.subject,
    required this.description,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      complaintId: json['complaint_id'] as String,
      category: json['category'] as String,
      subject: json['subject'] as String,
      description: json['description'] as String,
      status: json['status'] as String? ?? 'Open',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'complaint_id': complaintId,
      'category': category,
      'subject': subject,
      'description': description,
      'status': status,
    };
  }
}
