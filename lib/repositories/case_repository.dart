import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/supabase_service.dart';
import '../models/case_model.dart';
import '../models/document_model.dart';

class CaseRepository {
  final SupabaseClient _client = SupabaseService().client;

  Future<CaseModel?> createCase(String userId, String title, String description) async {
    try {
      final data = await _client.from('cases').insert({
        'user_id': userId,
        'title': title,
        'description': description,
      }).select().single();
      return CaseModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  Future<void> sendCaseRequest(String caseId, String lawyerId) async {
    await _client.from('case_requests').insert({
      'case_id': caseId,
      'lawyer_id': lawyerId,
    });
  }

  Future<List<CaseModel>> getUserCases(String userId) async {
    try {
      final data = await _client.from('cases').select('*, lawyers(*, profiles(*))').eq('user_id', userId).order('created_at', ascending: false);
      return (data as List).map((e) => CaseModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<CaseModel>> getLawyerCases(String lawyerId) async {
    try {
      final data = await _client.from('cases').select('*, profiles(*)').eq('lawyer_id', lawyerId).order('created_at', ascending: false);
      return (data as List).map((e) => CaseModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> uploadDocumentMetadata(String caseId, String userId, String fileUrl, String fileName) async {
    await _client.from('documents').insert({
      'case_id': caseId,
      'uploaded_by': userId,
      'file_url': fileUrl,
      'file_name': fileName,
    });
  }

  Future<List<DocumentModel>> getCaseDocuments(String caseId) async {
    try {
      final data = await _client.from('documents').select('*, profiles(*)').eq('case_id', caseId);
      return (data as List).map((e) => DocumentModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }
}
