import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/supabase_service.dart';
import '../models/hearing_model.dart';

class BenchClerkRepository {
  final SupabaseClient _client = SupabaseService().client;

  Future<void> completeClerkProfile(String userId, String courtNumber) async {
    await _client.from('bench_clerks').insert({
      'id': userId,
      'court_number': courtNumber,
    });
  }

  Future<List<HearingModel>> getAssignedHearings(String clerkId) async {
    try {
      final data = await _client
          .from('hearings')
          .select('*, cases(*)')
          .eq('bench_clerk_id', clerkId)
          .order('hearing_date', ascending: true);
      return (data as List).map((e) => HearingModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> scheduleHearing(String caseId, String clerkId, DateTime date, String courtNumber) async {
    await _client.from('hearings').insert({
      'case_id': caseId,
      'bench_clerk_id': clerkId,
      'hearing_date': date.toIso8601String(),
      'court_number': courtNumber,
      'status': 'scheduled',
    });
  }

  Future<void> verifyDocument(String documentId, bool isVerified) async {
    await _client.from('documents').update({'is_verified': isVerified}).eq('id', documentId);
  }
}
