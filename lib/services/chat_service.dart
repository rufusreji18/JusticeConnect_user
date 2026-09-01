import '../models/chat_message_model.dart';
import 'supabase_service.dart';

class ChatService {
  final _client = SupabaseService.client;

  Future<List<ChatMessageModel>> getCaseMessages(String caseId) async {
    final response = await _client
        .from('chat_messages')
        .select()
        .eq('case_id', caseId)
        .order('created_at', ascending: true);
        
    return (response as List).map((json) => ChatMessageModel.fromJson(json)).toList();
  }

  Future<ChatMessageModel> sendMessage(ChatMessageModel message) async {
    final response = await _client
        .from('chat_messages')
        .insert(message.toJson())
        .select()
        .single();
        
    return ChatMessageModel.fromJson(response);
  }

  Stream<List<Map<String, dynamic>>> getChatStream(String caseId) {
    return _client
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .eq('case_id', caseId)
        .order('created_at');
  }

  Future<void> markMessagesAsRead(String caseId, String receiverId) async {
    await _client
        .from('chat_messages')
        .update({'is_read': true})
        .eq('case_id', caseId)
        .eq('receiver_id', receiverId)
        .eq('is_read', false);
  }
}
