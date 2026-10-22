/// Client-side enum representing provider-neutral payment status (PAY-001, PAY-002).
enum PaymentStatus {
  initiated,
  pendingProvider,
  authorized,
  captured,
  failed,
  cancelled,
  refunded;

  static PaymentStatus fromString(String? val) {
    switch (val?.toUpperCase()) {
      case 'INITIATED':
        return PaymentStatus.initiated;
      case 'PENDING_PROVIDER':
        return PaymentStatus.pendingProvider;
      case 'AUTHORIZED':
        return PaymentStatus.authorized;
      case 'CAPTURED':
        return PaymentStatus.captured;
      case 'FAILED':
        return PaymentStatus.failed;
      case 'CANCELLED':
        return PaymentStatus.cancelled;
      case 'REFUNDED':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.initiated;
    }
  }

  String toDbString() {
    switch (this) {
      case PaymentStatus.initiated:
        return 'INITIATED';
      case PaymentStatus.pendingProvider:
        return 'PENDING_PROVIDER';
      case PaymentStatus.authorized:
        return 'AUTHORIZED';
      case PaymentStatus.captured:
        return 'CAPTURED';
      case PaymentStatus.failed:
        return 'FAILED';
      case PaymentStatus.cancelled:
        return 'CANCELLED';
      case PaymentStatus.refunded:
        return 'REFUNDED';
    }
  }

  String get localizedUz {
    switch (this) {
      case PaymentStatus.initiated:
        return 'Boshlandi';
      case PaymentStatus.pendingProvider:
        return 'Toʻlov kutilmoqda';
      case PaymentStatus.authorized:
        return 'Avtorizatsiya qilindi';
      case PaymentStatus.captured:
        return 'Toʻlandi';
      case PaymentStatus.failed:
        return 'Toʻlov amalga oshmadi';
      case PaymentStatus.cancelled:
        return 'Bekor qilindi';
      case PaymentStatus.refunded:
        return 'Qaytarildi';
    }
  }
}

/// Client-side model representing a payment transaction from /api/v1/payments/*.
class PaymentModel {
  final String id;
  final String orderId;
  final String buyerUserId;
  final String paymentIntentReference;
  final String providerName;
  final String? providerTransactionId;
  final double amount;
  final String currency;
  final PaymentStatus status;
  final String? idempotencyKey;
  final String? failureReason;
  final DateTime? expiresAt;
  final DateTime? confirmedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PaymentModel({
    required this.id,
    required this.orderId,
    required this.buyerUserId,
    required this.paymentIntentReference,
    required this.providerName,
    this.providerTransactionId,
    required this.amount,
    required this.currency,
    required this.status,
    this.idempotencyKey,
    this.failureReason,
    this.expiresAt,
    this.confirmedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      buyerUserId: json['buyerUserId'] as String,
      paymentIntentReference: json['paymentIntentReference'] as String? ?? '',
      providerName: json['providerName'] as String? ?? 'MOCK_SANDBOX',
      providerTransactionId: json['providerTransactionId'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'UZS',
      status: PaymentStatus.fromString(json['status'] as String?),
      idempotencyKey: json['idempotencyKey'] as String?,
      failureReason: json['failureReason'] as String?,
      expiresAt: json['expiresAt'] != null ? DateTime.tryParse(json['expiresAt'] as String) : null,
      confirmedAt: json['confirmedAt'] != null ? DateTime.tryParse(json['confirmedAt'] as String) : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'buyerUserId': buyerUserId,
      'paymentIntentReference': paymentIntentReference,
      'providerName': providerName,
      'providerTransactionId': providerTransactionId,
      'amount': amount,
      'currency': currency,
      'status': status.toDbString(),
      'idempotencyKey': idempotencyKey,
      'failureReason': failureReason,
      'expiresAt': expiresAt?.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  bool get isSuccessful => status == PaymentStatus.captured;
  bool get isPending => status == PaymentStatus.initiated || status == PaymentStatus.pendingProvider;
  bool get isFailed => status == PaymentStatus.failed;
}

/// Result returned from payment webhook or simulation.
class PaymentWebhookResultModel {
  final bool success;
  final String? paymentId;
  final String status;
  final String message;

  const PaymentWebhookResultModel({
    required this.success,
    this.paymentId,
    required this.status,
    required this.message,
  });

  factory PaymentWebhookResultModel.fromJson(Map<String, dynamic> json) {
    return PaymentWebhookResultModel(
      success: json['success'] as bool? ?? false,
      paymentId: json['paymentId'] as String?,
      status: json['status'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}
