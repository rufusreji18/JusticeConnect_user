import '../models/hearing_model.dart';
import 'supabase_service.dart';

class HearingService {
  final _client = SupabaseService.client;

  Future<List<HearingModel>> getCaseHearings(String caseId) async {
    final response = await _client
        .from('hearings')
        .select()
        .eq('case_id', caseId)
        .order('hearing_date', ascending: true);
        
    return (response as List).map((json) => HearingModel.fromJson(json)).toList();
  }
}
