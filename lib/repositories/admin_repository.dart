import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/supabase_service.dart';
import '../models/lawyer_model.dart';
import '../models/bench_clerk_model.dart';
import '../models/complaint_model.dart';

class AdminRepository {
  final SupabaseClient _client = SupabaseService().client;

  Future<List<LawyerModel>> getUnverifiedLawyers() async {
    try {
      final data = await _client.from('lawyers').select('*, profiles(*)').eq('is_verified', false);
      return (data as List).map((e) => LawyerModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> verifyLawyer(String lawyerId, bool accept) async {
    if (accept) {
      await _client.from('lawyers').update({'is_verified': true}).eq('id', lawyerId);
    } else {
      // In a real app, you might want to mark it as rejected instead of deleting, but for now we can just leave it or delete.
      await _client.from('lawyers').delete().eq('id', lawyerId);
    }
  }

  Future<List<BenchClerkModel>> getUnverifiedClerks() async {
    try {
      final data = await _client.from('bench_clerks').select('*, profiles(*)').eq('is_verified', false);
      return (data as List).map((e) => BenchClerkModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> verifyClerk(String clerkId, bool accept) async {
    if (accept) {
      await _client.from('bench_clerks').update({'is_verified': true}).eq('id', clerkId);
    } else {
      await _client.from('bench_clerks').delete().eq('id', clerkId);
    }
  }

  Future<List<ComplaintModel>> getComplaints() async {
    try {
      final data = await _client.from('complaints').select('*, profiles(*)').order('created_at', ascending: false);
      return (data as List).map((e) => ComplaintModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }
}
