import 'package:flutter/material.dart';
import '../models/case_model.dart';
import '../services/case_service.dart';

class CaseProvider with ChangeNotifier {
  final CaseService _caseService = CaseService();
  
  List<CaseModel> _cases = [];
  bool _isLoading = false;
  String? _error;

  List<CaseModel> get cases => _cases;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCases() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cases = await _caseService.getUserCases();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCase(CaseModel newCase) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final createdCase = await _caseService.createCase(newCase);
      _cases.insert(0, createdCase);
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
