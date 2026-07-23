class Complaint {
  final String complaintId;
  final String userId;
  final String subject;
  final String description;
  final String status; // 'Open', 'In Progress', 'Resolved', 'Closed'
  final String? assignedAdmin;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  Complaint({
    required this.complaintId,
    required this.userId,
    required this.subject,
    required this.description,
    required this.status,
    this.assignedAdmin,
    required this.createdAt,
    this.resolvedAt,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      complaintId: json['complaint_id'] as String,
      userId: json['user_id'] as String,
      subject: json['subject'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'Open',
      assignedAdmin: json['assigned_admin'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      resolvedAt: json['resolved_at'] != null ? DateTime.tryParse(json['resolved_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'complaint_id': complaintId,
      'user_id': userId,
      'subject': subject,
      'description': description,
      'status': status,
      'assigned_admin': assignedAdmin,
      'created_at': createdAt.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }
}
