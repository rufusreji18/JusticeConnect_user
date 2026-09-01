import 'dart:io';
import '../models/document_model.dart';
import 'supabase_service.dart';

class DocumentService {
  final _client = SupabaseService.client;

  Future<List<DocumentModel>> getCaseDocuments(String caseId) async {
    final response = await _client
        .from('documents')
        .select()
        .eq('case_id', caseId)
        .order('uploaded_at', ascending: false);
        
    return (response as List).map((json) => DocumentModel.fromJson(json)).toList();
  }

  Future<DocumentModel> uploadDocument(File file, String userId, String caseId, String documentName, String documentType) async {
    final fileExt = file.path.split('.').last;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final filePath = '$userId/$caseId/$fileName';

    await _client.storage.from('case-documents').upload(filePath, file);

    final newDoc = DocumentModel(
      id: '', // Supabase will generate
      caseId: caseId,
      uploadedBy: userId,
      documentName: documentName,
      documentType: documentType,
      storagePath: filePath,
      verificationStatus: 'Pending',
    );

    final response = await _client
        .from('documents')
        .insert(newDoc.toJson())
        .select()
        .single();
        
    return DocumentModel.fromJson(response);
  }

  Future<String> getDocumentUrl(String storagePath) async {
    return await _client.storage.from('case-documents').createSignedUrl(storagePath, 60); // 1 minute expiry
  }

  Future<void> deleteDocument(String id, String storagePath) async {
    await _client.from('documents').delete().eq('id', id);
    await _client.storage.from('case-documents').remove([storagePath]);
  }
}
