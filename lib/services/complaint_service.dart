import '../models/complaint_model.dart';
import 'supabase_service.dart';

class ComplaintService {
  final _client = SupabaseService.client;

  Future<List<ComplaintModel>> getUserComplaints() async {
    final response = await _client
        .from('complaints')
        .select()
        .order('created_at', ascending: false);
        
    return (response as List).map((json) => ComplaintModel.fromJson(json)).toList();
  }

  Future<ComplaintModel> submitComplaint(ComplaintModel complaint) async {
    final response = await _client
        .from('complaints')
        .insert(complaint.toJson())
        .select()
        .single();
        
    return ComplaintModel.fromJson(response);
  }
}
