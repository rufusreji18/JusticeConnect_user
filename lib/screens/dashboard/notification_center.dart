import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../models/notification.dart';

class NotificationCenter extends StatefulWidget {
  const NotificationCenter({Key? key}) : super(key: key);

  @override
  State<NotificationCenter> createState() => _NotificationCenterState();
}

class _NotificationCenterState extends State<NotificationCenter> {
  bool _isLoading = false;
  List<NotificationModel> _notifications = [];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() {
      _isLoading = true;
    });

    final service = Provider.of<SupabaseService>(context, listen: false);
    final data = await service.getNotifications();

    if (mounted) {
      setState(() {
        _notifications = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _markAllRead() async {
    final service = Provider.of<SupabaseService>(context, listen: false);
    await service.markAllNotificationsRead();
    await _fetchNotifications();
  }

  Future<void> _markAsRead(String id) async {
    final service = Provider.of<SupabaseService>(context, listen: false);
    await service.markNotificationRead(id);
    await _fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Notification Center"),
        actions: [
          if (_notifications.any((n) => n.isUnread))
            TextButton(
              onPressed: _markAllRead,
              child: const Text("Mark all read", style: TextStyle(fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _notifications.length,
                  itemBuilder: (context, idx) {
                    final notif = _notifications[idx];
                    return _buildNotificationItem(notif);
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.border.withOpacity(0.5),
            child: Icon(Icons.notifications_off_outlined, size: 36, color: Colors.grey[400]),
          ),
          const SizedBox(height: 16),
          Text(
            "All Caught Up!",
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "You have no notifications at the moment.",
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notif) {
    return Card(
      color: notif.isUnread ? Colors.white : const Color(0xFFF1F5F9),
      elevation: notif.isUnread ? 1.5 : 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: notif.isUnread ? AppColors.primaryLight.withOpacity(0.2) : Colors.transparent,
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: _getCategoryColor(notif.notificationType).withOpacity(0.1),
          child: Icon(
            _getCategoryIcon(notif.notificationType),
            color: _getCategoryColor(notif.notificationType),
            size: 20,
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                notif.title,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: notif.isUnread ? FontWeight.bold : FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              _formatDate(notif.createdAt),
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            notif.message,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: notif.isUnread ? AppColors.textSecondary : Colors.grey[600],
              height: 1.35,
            ),
          ),
        ),
        trailing: notif.isUnread
            ? InkWell(
                onTap: () => _markAsRead(notif.notificationId),
                child: const CircleAvatar(
                  radius: 5,
                  backgroundColor: AppColors.primaryLight,
                ),
              )
            : null,
        onTap: () {
          if (notif.isUnread) {
            _markAsRead(notif.notificationId);
          }
          // Route user based on notification content
          if (notif.relatedCaseId != null) {
            Navigator.pushNamed(context, '/case-details', arguments: notif.relatedCaseId);
          }
        },
      ),
    );
  }

  IconData _getCategoryIcon(String type) {
    switch (type.toLowerCase()) {
      case 'request':
        return Icons.gavel_rounded;
      case 'chat':
        return Icons.chat_bubble_outline_rounded;
      case 'hearing':
        return Icons.notification_important_outlined;
      case 'document':
        return Icons.folder_open_outlined;
      case 'payment':
        return Icons.payment_outlined;
      case 'appointment':
        return Icons.calendar_month_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _getCategoryColor(String type) {
    switch (type.toLowerCase()) {
      case 'request':
        return AppColors.primary;
      case 'chat':
        return AppColors.success;
      case 'hearing':
        return AppColors.warning;
      case 'document':
        return AppColors.info;
      case 'payment':
        return AppColors.success;
      case 'appointment':
        return Colors.purple;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return "${difference.inMinutes}m ago";
    } else if (difference.inHours < 24) {
      return "${difference.inHours}h ago";
    } else {
      return DateFormat('dd MMM').format(date);
    }
  }
}
