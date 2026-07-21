import 'package:flutter/material.dart';
import '../repositories/admin_repository.dart';
import '../models/lawyer_model.dart';
import '../models/bench_clerk_model.dart';
import '../models/complaint_model.dart';

class AdminProvider extends ChangeNotifier {
  final AdminRepository _adminRepository = AdminRepository();
  
  List<LawyerModel> _unverifiedLawyers = [];
  List<BenchClerkModel> _unverifiedClerks = [];
  List<ComplaintModel> _complaints = [];
  bool _isLoading = false;

  List<LawyerModel> get unverifiedLawyers => _unverifiedLawyers;
  List<BenchClerkModel> get unverifiedClerks => _unverifiedClerks;
  List<ComplaintModel> get complaints => _complaints;
  bool get isLoading => _isLoading;

  Future<void> loadUnverifiedLawyers() async {
    _setLoading(true);
    _unverifiedLawyers = await _adminRepository.getUnverifiedLawyers();
    _setLoading(false);
  }

  Future<void> loadUnverifiedClerks() async {
    _setLoading(true);
    _unverifiedClerks = await _adminRepository.getUnverifiedClerks();
    _setLoading(false);
  }

  Future<void> loadComplaints() async {
    _setLoading(true);
    _complaints = await _adminRepository.getComplaints();
    _setLoading(false);
  }

  Future<void> verifyLawyer(String lawyerId, bool accept) async {
    _setLoading(true);
    await _adminRepository.verifyLawyer(lawyerId, accept);
    _unverifiedLawyers.removeWhere((element) => element.id == lawyerId);
    _setLoading(false);
  }

  Future<void> verifyClerk(String clerkId, bool accept) async {
    _setLoading(true);
    await _adminRepository.verifyClerk(clerkId, accept);
    _unverifiedClerks.removeWhere((element) => element.id == clerkId);
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
