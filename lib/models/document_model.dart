import 'profile_model.dart';

class DocumentModel {
  final String id;
  final String caseId;
  final String uploadedBy;
  final String fileUrl;
  final String fileName;
  final bool isVerified;
  final DateTime? createdAt;
  
  final ProfileModel? uploader;

  DocumentModel({
    required this.id,
    required this.caseId,
    required this.uploadedBy,
    required this.fileUrl,
    required this.fileName,
    this.isVerified = false,
    this.createdAt,
    this.uploader,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'],
      caseId: json['case_id'],
      uploadedBy: json['uploaded_by'],
      fileUrl: json['file_url'],
      fileName: json['file_name'],
      isVerified: json['is_verified'] ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      uploader: json['profiles'] != null ? ProfileModel.fromJson(json['profiles']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'case_id': caseId,
      'uploaded_by': uploadedBy,
      'file_url': fileUrl,
      'file_name': fileName,
      'is_verified': isVerified,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
