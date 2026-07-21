import 'dart:async';
import 'package:flutter/material.dart';
import '../repositories/chat_repository.dart';
import '../models/message_model.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepository _chatRepository = ChatRepository();
  
  List<MessageModel> _messages = [];
  StreamSubscription? _messagesSubscription;

  List<MessageModel> get messages => _messages;

  void startListening(String caseId) {
    _messagesSubscription?.cancel();
    _messagesSubscription = _chatRepository.getMessagesStream(caseId).listen((messagesList) {
      _messages = messagesList;
      notifyListeners();
    });
  }

  Future<void> sendMessage(String caseId, String senderId, String content) async {
    if (content.trim().isEmpty) return;
    await _chatRepository.sendMessage(caseId, senderId, content.trim());
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    super.dispose();
  }
}
