import 'package:flutter/material.dart';
import '../models/feedback_model.dart';
import '../services/feedback_service.dart';

class FeedbackProvider with ChangeNotifier {
  final FeedbackService _feedbackService = FeedbackService();
  
  List<FeedbackModel> _feedbacks = [];
  bool _isLoading = false;
  String? _error;

  List<FeedbackModel> get feedbacks => _feedbacks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadFeedbacks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _feedbacks = await _feedbackService.getUserFeedback();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitFeedback(FeedbackModel feedback) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newFeedback = await _feedbackService.submitFeedback(feedback);
      _feedbacks.insert(0, newFeedback);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
