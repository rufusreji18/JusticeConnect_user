class PaymentModel {
  final String id;
  final String appointmentId;
  final String userId;
  final double amount;
  final String paymentMethod;
  final String? transactionId;
  final String status;
  final DateTime? paidAt;
  final DateTime? createdAt;

  PaymentModel({
    required this.id,
    required this.appointmentId,
    required this.userId,
    required this.amount,
    required this.paymentMethod,
    this.transactionId,
    required this.status,
    this.paidAt,
    this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String,
      appointmentId: json['appointment_id'] as String,
      userId: json['user_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String,
      transactionId: json['transaction_id'] as String?,
      status: json['status'] as String? ?? 'Pending',
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appointment_id': appointmentId,
      'user_id': userId,
      'amount': amount,
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      'status': status,
      'paid_at': paidAt?.toIso8601String(),
    };
  }
}
