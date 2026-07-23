class DocumentModel {
  final String documentId;
  final String? caseId;
  final String uploadedBy;
  final String? verifiedBy;
  final String documentName;
  final String? documentType;
  final String filePath; // Path/URL in Supabase Storage
  final DateTime uploadDate;
  final String verificationStatus; // 'Pending', 'Verified', 'Rejected'
  final String? remarks;

  DocumentModel({
    required this.documentId,
    this.caseId,
    required this.uploadedBy,
    this.verifiedBy,
    required this.documentName,
    this.documentType,
    required this.filePath,
    required this.uploadDate,
    required this.verificationStatus,
    this.remarks,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      documentId: json['document_id'] as String,
      caseId: json['case_id'] as String?,
      uploadedBy: json['uploaded_by'] as String,
      verifiedBy: json['verified_by'] as String?,
      documentName: json['document_name'] as String? ?? 'Unnamed Document',
      documentType: json['document_type'] as String?,
      filePath: json['file_path'] as String? ?? '',
      uploadDate: json['upload_date'] != null ? DateTime.parse(json['upload_date'] as String) : DateTime.now(),
      verificationStatus: json['verification_status'] as String? ?? 'Pending',
      remarks: json['remarks'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'document_id': documentId,
      'case_id': caseId,
      'uploaded_by': uploadedBy,
      'verified_by': verifiedBy,
      'document_name': documentName,
      'document_type': documentType,
      'file_path': filePath,
      'upload_date': uploadDate.toIso8601String(),
      'verification_status': verificationStatus,
      'remarks': remarks,
    };
  }

  bool get isPending => verificationStatus == 'Pending';
  bool get isVerified => verificationStatus == 'Verified';
  bool get isRejected => verificationStatus == 'Rejected';
}
