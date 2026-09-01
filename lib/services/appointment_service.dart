import '../models/appointment_model.dart';
import 'supabase_service.dart';

class AppointmentService {
  final _client = SupabaseService.client;

  Future<List<AppointmentModel>> getUserAppointments() async {
    final response = await _client
        .from('appointments')
        .select('*, lawyer:lawyer_id(*)')
        .order('appointment_date', ascending: true);
        
    return (response as List).map((json) => AppointmentModel.fromJson(json)).toList();
  }

  Future<AppointmentModel> createAppointment(AppointmentModel appointment) async {
    final response = await _client
        .from('appointments')
        .insert(appointment.toJson())
        .select()
        .single();
        
    return AppointmentModel.fromJson(response);
  }

  Future<void> updateAppointmentStatus(String appointmentId, String status) async {
    await _client
        .from('appointments')
        .update({'status': status})
        .eq('id', appointmentId);
  }
}
