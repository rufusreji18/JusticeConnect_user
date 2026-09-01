import '../models/feedback_model.dart';
import 'supabase_service.dart';

class FeedbackService {
  final _client = SupabaseService.client;

  Future<List<FeedbackModel>> getUserFeedback() async {
    final response = await _client
        .from('feedback')
        .select()
        .order('created_at', ascending: false);
        
    return (response as List).map((json) => FeedbackModel.fromJson(json)).toList();
  }

  Future<FeedbackModel> submitFeedback(FeedbackModel feedback) async {
    final response = await _client
        .from('feedback')
        .insert(feedback.toJson())
        .select()
        .single();
        
    return FeedbackModel.fromJson(response);
  }
}
