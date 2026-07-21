import 'package:flutter/material.dart';
import '../repositories/case_repository.dart';
import '../models/case_model.dart';
import '../models/document_model.dart';

class CaseProvider extends ChangeNotifier {
  final CaseRepository _caseRepository = CaseRepository();
  
  List<CaseModel> _userCases = [];
  List<DocumentModel> _currentCaseDocuments = [];
  bool _isLoading = false;

  List<CaseModel> get userCases => _userCases;
  List<DocumentModel> get currentCaseDocuments => _currentCaseDocuments;
  bool get isLoading => _isLoading;

  Future<void> loadUserCases(String userId) async {
    _setLoading(true);
    _userCases = await _caseRepository.getUserCases(userId);
    _setLoading(false);
  }
  
  Future<void> loadLawyerCases(String lawyerId) async {
    _setLoading(true);
    _userCases = await _caseRepository.getLawyerCases(lawyerId);
    _setLoading(false);
  }

  Future<void> loadCaseDocuments(String caseId) async {
    _setLoading(true);
    _currentCaseDocuments = await _caseRepository.getCaseDocuments(caseId);
    _setLoading(false);
  }

  Future<bool> createNewCase(String userId, String title, String description) async {
    _setLoading(true);
    final newCase = await _caseRepository.createCase(userId, title, description);
    if (newCase != null) {
      _userCases.insert(0, newCase);
      _setLoading(false);
      return true;
    }
    _setLoading(false);
    return false;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
