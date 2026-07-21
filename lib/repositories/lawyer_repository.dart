import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/supabase_service.dart';
import '../models/case_request_model.dart';

class LawyerRepository {
  final SupabaseClient _client = SupabaseService().client;

  Future<void> completeLawyerProfile(String userId, String barCouncilNumber, int experienceYears, String specialization) async {
    await _client.from('lawyers').insert({
      'id': userId,
      'bar_council_number': barCouncilNumber,
      'experience_years': experienceYears,
      'specialization': specialization,
    });
  }

  Future<List<CaseRequestModel>> getIncomingRequests(String lawyerId) async {
    try {
      final data = await _client
          .from('case_requests')
          .select('*, cases(*, profiles(*))')
          .eq('lawyer_id', lawyerId)
          .eq('status', 'pending');
      return (data as List).map((e) => CaseRequestModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> respondToRequest(String requestId, String caseId, String lawyerId, bool accept) async {
    final status = accept ? 'accepted' : 'rejected';
    
    await _client.from('case_requests').update({'status': status}).eq('id', requestId);
    
    if (accept) {
      await _client.from('cases').update({
        'lawyer_id': lawyerId,
        'status': 'active'
      }).eq('id', caseId);
    }
  }
}
