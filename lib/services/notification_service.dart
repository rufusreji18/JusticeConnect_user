import '../models/notification_model.dart';
import 'supabase_service.dart';

class NotificationService {
  final _client = SupabaseService.client;

  Future<List<NotificationModel>> getUserNotifications() async {
    final response = await _client
        .from('notifications')
        .select()
        .order('created_at', ascending: false);
        
    return (response as List).map((json) => NotificationModel.fromJson(json)).toList();
  }

  Future<void> markAsRead(String id) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', id);
  }

  Future<void> markAllAsRead() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }
}
