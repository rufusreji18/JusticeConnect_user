import '../models/ai_query_model.dart';
import 'supabase_service.dart';

class AIQueryService {
  final _client = SupabaseService.client;

  Future<List<AIQueryModel>> getUserQueries() async {
    final response = await _client
        .from('ai_query')
        .select()
        .order('created_at', ascending: false);
        
    return (response as List).map((json) => AIQueryModel.fromJson(json)).toList();
  }

  Future<AIQueryModel> saveQuery(AIQueryModel query) async {
    final response = await _client
        .from('ai_query')
        .insert(query.toJson())
        .select()
        .single();
        
    return AIQueryModel.fromJson(response);
  }
}
