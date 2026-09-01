import 'dart:async';
import 'package:flutter/material.dart';
import '../models/chat_message_model.dart';
import '../services/chat_service.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();
  
  List<ChatMessageModel> _messages = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _chatSubscription;

  List<ChatMessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMessages(String caseId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _messages = await _chatService.getCaseMessages(caseId);
      _subscribeToChat(caseId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _subscribeToChat(String caseId) {
    _chatSubscription?.cancel();
    _chatSubscription = _chatService.getChatStream(caseId).listen((data) {
      _messages = data.map((json) => ChatMessageModel.fromJson(json)).toList();
      notifyListeners();
    });
  }

  Future<void> sendMessage(ChatMessageModel message) async {
    try {
      await _chatService.sendMessage(message);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markMessagesAsRead(String caseId, String receiverId) async {
    try {
      await _chatService.markMessagesAsRead(caseId, receiverId);
    } catch (e) {
      print('Error marking messages as read: $e');
    }
  }

  final List<ChatMessageModel> _aiMessages = [
    ChatMessageModel(
      id: 'welcome',
      caseId: 'ai',
      senderId: 'ai',
      receiverId: 'user',
      message: 'Hello! I am JusticeAI, your legal assistant. How can I help you today?',
      isRead: true,
      createdAt: DateTime.now(),
    ),
  ];

  List<ChatMessageModel> get aiMessages => _aiMessages;

  Future<void> sendToAI(String text, {String? category}) async {
    // Add user message
    final userMsg = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      caseId: 'ai',
      senderId: 'user',
      receiverId: 'ai',
      message: text,
      isRead: true,
      createdAt: DateTime.now(),
    );
    _aiMessages.add(userMsg);
    notifyListeners();

    // Mock AI response for now (until we implement Groq API)
    await Future.delayed(const Duration(seconds: 1));
    
    String response = "Thank you for asking. Based on your query regarding ${category ?? 'general legal matters'}, here is what you need to know:\n\n1. This is a mock AI response.\n2. To get real assistance, please consult a verified lawyer on our platform.\n3. Make sure to configure your Groq API key in the environment.";
    
    final aiMsg = ChatMessageModel(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      caseId: 'ai',
      senderId: 'ai',
      receiverId: 'user',
      message: response,
      isRead: true,
      createdAt: DateTime.now(),
    );
    _aiMessages.add(aiMsg);
    notifyListeners();
  }

  @override
  void dispose() {
    _chatSubscription?.cancel();
    super.dispose();
  }
}
