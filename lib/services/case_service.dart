import '../models/case_model.dart';
import 'supabase_service.dart';

class CaseService {
  final _client = SupabaseService.client;

  Future<List<CaseModel>> getUserCases() async {
    final response = await _client
        .from('cases')
        .select('*, lawyer:lawyer_id(*)')
        .order('registered_date', ascending: false);
    
    return (response as List).map((json) => CaseModel.fromJson(json)).toList();
  }

  Future<CaseModel> createCase(CaseModel newCase) async {
    final response = await _client
        .from('cases')
        .insert(newCase.toJson())
        .select()
        .single();
    
    return CaseModel.fromJson(response);
  }

  Future<CaseModel> updateCaseStatus(String caseId, String status) async {
    final response = await _client
        .from('cases')
        .update({'status': status})
        .eq('id', caseId)
        .select()
        .single();
    
    return CaseModel.fromJson(response);
  }
}
