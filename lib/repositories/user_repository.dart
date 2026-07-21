import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/supabase_service.dart';
import '../models/profile_model.dart';
import '../models/lawyer_model.dart';

class UserRepository {
  final SupabaseClient _client = SupabaseService().client;

  Future<ProfileModel?> getProfile(String userId) async {
    try {
      final data = await _client.from('profiles').select().eq('id', userId).single();
      return ProfileModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProfile(String userId, Map<String, dynamic> updates) async {
    await _client.from('profiles').update(updates).eq('id', userId);
  }

  Future<List<LawyerModel>> searchVerifiedLawyers(String? query) async {
    try {
      var request = _client.from('lawyers').select('*, profiles(*)').eq('is_verified', true);
      
      if (query != null && query.isNotEmpty) {
        // basic search on specialization or name (requires text search in Supabase, simplifying here)
        // using ilike on specialization for demo
        request = request.ilike('specialization', '%$query%');
      }
      
      final data = await request;
      return (data as List).map((e) => LawyerModel.fromJson(e)).toList();
    } catch (e) {
      print('Search Lawyers Error: $e');
      return [];
    }
  }
}
