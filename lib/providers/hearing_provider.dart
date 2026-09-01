import 'package:flutter/material.dart';
import '../models/hearing_model.dart';
import '../services/hearing_service.dart';

class HearingProvider with ChangeNotifier {
  final HearingService _hearingService = HearingService();
  
  List<HearingModel> _hearings = [];
  bool _isLoading = false;
  String? _error;

  List<HearingModel> get hearings => _hearings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadHearings(String caseId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _hearings = await _hearingService.getCaseHearings(caseId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
