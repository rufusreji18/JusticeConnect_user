import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/supabase_service.dart';
import '../models/message_model.dart';

class ChatRepository {
  final SupabaseClient _client = SupabaseService().client;

  Stream<List<MessageModel>> getMessagesStream(String caseId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('case_id', caseId)
        .order('created_at', ascending: true)
        .map((data) => data.map((e) => MessageModel.fromJson(e)).toList());
  }

  Future<void> sendMessage(String caseId, String senderId, String content) async {
    await _client.from('messages').insert({
      'case_id': caseId,
      'sender_id': senderId,
      'content': content,
    });
  }
}
