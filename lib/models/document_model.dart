class DocumentModel {
  final String id;
  final String caseId;
  final String uploadedBy;
  final String documentName;
  final String? documentType;
  final String storagePath;
  final String verificationStatus;
  final DateTime? uploadedAt;
  final DateTime? verifiedAt;

  DocumentModel({
    required this.id,
    required this.caseId,
    required this.uploadedBy,
    required this.documentName,
    this.documentType,
    required this.storagePath,
    required this.verificationStatus,
    this.uploadedAt,
    this.verifiedAt,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      caseId: json['case_id'] as String,
      uploadedBy: json['uploaded_by'] as String,
      documentName: json['document_name'] as String,
      documentType: json['document_type'] as String?,
      storagePath: json['storage_path'] as String,
      verificationStatus: json['verification_status'] as String? ?? 'Pending',
      uploadedAt: json['uploaded_at'] != null ? DateTime.parse(json['uploaded_at']) : null,
      verifiedAt: json['verified_at'] != null ? DateTime.parse(json['verified_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'case_id': caseId,
      'uploaded_by': uploadedBy,
      'document_name': documentName,
      'document_type': documentType,
      'storage_path': storagePath,
      'verification_status': verificationStatus,
    };
  }
}
