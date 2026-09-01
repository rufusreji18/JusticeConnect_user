import '../models/payment_model.dart';
import 'supabase_service.dart';

class PaymentService {
  final _client = SupabaseService.client;

  Future<List<PaymentModel>> getUserPayments() async {
    final response = await _client
        .from('payments')
        .select()
        .order('created_at', ascending: false);
        
    return (response as List).map((json) => PaymentModel.fromJson(json)).toList();
  }

  Future<PaymentModel> createPaymentRecord(PaymentModel payment) async {
    final response = await _client
        .from('payments')
        .insert(payment.toJson())
        .select()
        .single();
        
    return PaymentModel.fromJson(response);
  }
}
