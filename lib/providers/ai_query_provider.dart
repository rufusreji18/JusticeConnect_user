import 'package:flutter/material.dart';
import '../models/ai_query_model.dart';
import '../services/ai_query_service.dart';

class AIQueryProvider with ChangeNotifier {
  final AIQueryService _aiQueryService = AIQueryService();
  
  List<AIQueryModel> _queries = [];
  bool _isLoading = false;
  String? _error;

  List<AIQueryModel> get queries => _queries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadQueries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _queries = await _aiQueryService.getUserQueries();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveQuery(AIQueryModel query) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newQuery = await _aiQueryService.saveQuery(query);
      _queries.insert(0, newQuery);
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
