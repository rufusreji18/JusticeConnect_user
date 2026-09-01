import 'package:flutter/material.dart';
import '../models/appointment_model.dart';
import '../services/appointment_service.dart';

class AppointmentProvider with ChangeNotifier {
  final AppointmentService _appointmentService = AppointmentService();
  
  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _error;

  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAppointments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _appointments = await _appointmentService.getUserAppointments();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bookAppointment(AppointmentModel appointment) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final createdAppointment = await _appointmentService.createAppointment(appointment);
      _appointments.add(createdAppointment);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<AppointmentModel> get upcomingAppointments {
    return _appointments.where((a) => a.status == 'Pending' || a.status == 'Confirmed').toList();
  }

  List<AppointmentModel> get pastAppointments {
    return _appointments.where((a) => a.status == 'Completed' || a.status == 'Cancelled').toList();
  }
}
