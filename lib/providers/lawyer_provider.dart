import 'package:flutter/material.dart';
import '../models/lawyer_model.dart';
import '../services/lawyer_service.dart';

class LawyerProvider with ChangeNotifier {
  final LawyerService _lawyerService = LawyerService();
  
  List<LawyerModel> _lawyers = [];
  bool _isLoading = false;
  String? _error;

  List<LawyerModel> get lawyers => _lawyers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadLawyers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _lawyers = await _lawyerService.getLawyers();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  LawyerModel? getLawyerById(String id) {
    try {
      return _lawyers.firstWhere((lawyer) => lawyer.id == id || lawyer.userId == id);
    } catch (e) {
      return null;
    }
  }
}
