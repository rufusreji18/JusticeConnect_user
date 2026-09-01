import '../models/lawyer_model.dart';
import 'supabase_service.dart';

class LawyerService {
  final _client = SupabaseService.client;

  Future<List<LawyerModel>> getLawyers() async {
    final response = await _client
        .from('lawyer_profile')
        .select('*, users!inner(*)')
        .eq('verification_status', 'Verified');
        
    return (response as List).map((json) => LawyerModel.fromJson(json)).toList();
  }

  Future<LawyerModel?> getLawyerById(String lawyerId) async {
    try {
      final response = await _client
          .from('lawyer_profile')
          .select('*, users!inner(*)')
          .eq('user_id', lawyerId)
          .single();
          
      return LawyerModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}
