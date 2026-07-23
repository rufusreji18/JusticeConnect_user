class CaseModel {
  final String caseId;
  final String userId;
  final String? lawyerId;
  final String? assignedClerkId;
  final String caseTitle;
  final String category;
  final String? description;
  final String priority; // 'Low', 'Medium', 'High'
  final String? courtName;
  final String? courtNumber;
  final String status; // 'Pending', 'Accepted', 'In Progress', 'Resolved', 'Closed'
  final DateTime createdDate;
  final DateTime? closedDate;

  // Joined fields for display
  final String? lawyerName;
  final String? lawyerPhoto;

  CaseModel({
    required this.caseId,
    required this.userId,
    this.lawyerId,
    this.assignedClerkId,
    required this.caseTitle,
    required this.category,
    this.description,
    required this.priority,
    this.courtName,
    this.courtNumber,
    required this.status,
    required this.createdDate,
    this.closedDate,
    this.lawyerName,
    this.lawyerPhoto,
  });

  factory CaseModel.fromJson(Map<String, dynamic> json) {
    // Check if lawyer user profile joined
    final lawyerProfile = json['lawyer_profile'] as Map<String, dynamic>?;
    final lawyerUser = lawyerProfile != null ? lawyerProfile['users'] as Map<String, dynamic>? : null;
    final name = lawyerUser != null ? lawyerUser['full_name'] as String? : json['lawyer_name'] as String?;
    final photo = lawyerUser != null ? lawyerUser['profile_photo'] as String? : json['lawyer_photo'] as String?;

    return CaseModel(
      caseId: json['case_id'] as String,
      userId: json['user_id'] as String,
      lawyerId: json['lawyer_id'] as String?,
      assignedClerkId: json['assigned_clerk_id'] as String?,
      caseTitle: json['case_title'] as String? ?? 'Untitled Case',
      category: json['category'] as String? ?? 'General',
      description: json['description'] as String?,
      priority: json['priority'] as String? ?? 'Medium',
      courtName: json['court_name'] as String?,
      courtNumber: json['court_number'] as String?,
      status: json['status'] as String? ?? 'Pending',
      createdDate: json['created_date'] != null ? DateTime.parse(json['created_date'] as String) : DateTime.now(),
      closedDate: json['closed_date'] != null ? DateTime.tryParse(json['closed_date'] as String) : null,
      lawyerName: name,
      lawyerPhoto: photo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'case_id': caseId,
      'user_id': userId,
      'lawyer_id': lawyerId,
      'assigned_clerk_id': assignedClerkId,
      'case_title': caseTitle,
      'category': category,
      'description': description,
      'priority': priority,
      'court_name': courtName,
      'court_number': courtNumber,
      'status': status,
      'created_date': createdDate.toIso8601String(),
      'closed_date': closedDate?.toIso8601String(),
    };
  }

  // Get current timeline stage index (1-based, 1 to 9)
  int get currentStageIndex {
    switch (status.toLowerCase()) {
      case 'pending':
        return 1; // Case Request
      case 'accepted':
        return 2; // Lawyer Accepted
      case 'in progress':
      case 'active':
        if (courtName == null || courtName!.isEmpty) {
          return 3; // Case Filed
        } else if (courtNumber != null && courtNumber!.contains("VERIFIED")) {
          return 5; // Documents Verified
        } else {
          return 4; // Documents Submitted
        }
      case 'resolved':
        return 8; // Judgment Delivered
      case 'closed':
        return 9; // Case Closed
      default:
        return 1;
    }
  }

  static List<String> get stages => [
    'Case Request',
    'Lawyer Accepted',
    'Case Filed',
    'Documents Submitted',
    'Documents Verified',
    'Hearing Scheduled',
    'Hearing Completed',
    'Judgment Delivered',
    'Case Closed',
  ];
}
