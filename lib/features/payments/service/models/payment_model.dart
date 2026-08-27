class PaymentModel {
  final String id;
  final String? tenantId;
  final String? tenantName;
  final String? propertyName;
  final String? unitName;
  final num amount;
  final String paymentMethod;
  final String status;
  final String? transactionReference;
  final String paymentDate;
  final String? fsNumber;
  final bool enabled;
  final bool isArchived;
  final String createdAt;

  PaymentModel({
    required this.id,
    this.tenantId,
    this.tenantName,
    this.propertyName,
    this.unitName,
    required this.amount,
    this.paymentMethod = 'Bank Transfer',
    this.status = 'Completed',
    this.transactionReference,
    required this.paymentDate,
    this.fsNumber,
    this.enabled = true,
    this.isArchived = false,
    this.createdAt = '',
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    String tName = 'Tenant';
    String pName = 'Property';
    String uName = 'Unit';

    if (json['tenant'] is Map<String, dynamic> && json['tenant']['name'] != null) {
      tName = json['tenant']['name'].toString();
    }
    if (json['lease'] is Map<String, dynamic>) {
      if (json['lease']['unit'] is Map<String, dynamic>) {
        uName = json['lease']['unit']['name']?.toString() ?? 'Unit';
        if (json['lease']['unit']['property'] is Map<String, dynamic>) {
          pName = json['lease']['unit']['property']['name']?.toString() ?? 'Property';
        }
      }
    }

    final isEnabled = json['enabled'] != false;
    final stat = json['status']?.toString() ?? 'Completed';

    return PaymentModel(
      id: json['id']?.toString() ?? '',
      tenantId: json['tenantId']?.toString(),
      tenantName: tName,
      propertyName: pName,
      unitName: uName,
      amount: json['amount'] is num ? json['amount'] : (json['totalAmount'] is num ? json['totalAmount'] : 0),
      paymentMethod: json['paymentMethod']?.toString() ?? 'Bank Transfer',
      status: stat,
      transactionReference: json['referenceNumber']?.toString() ?? json['transactionId']?.toString(),
      paymentDate: json['paymentDate']?.toString() ?? json['createdAt']?.toString() ?? '',
      fsNumber: json['fsNumber']?.toString(),
      enabled: isEnabled,
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenantId': tenantId,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'status': status,
      'paymentDate': paymentDate,
      'fsNumber': fsNumber,
    };
  }
}

class PaymentStatsSummary {
  final int totalPayments;
  final int pendingPayments;
  final int successfulPayments;
  final int rejectedPayments;
  final num expectedLeasePayment;
  final num collectedLeasePayment;
  final String dateRange;

  const PaymentStatsSummary({
    this.totalPayments = 0,
    this.pendingPayments = 0,
    this.successfulPayments = 0,
    this.rejectedPayments = 0,
    this.expectedLeasePayment = 0,
    this.collectedLeasePayment = 0,
    this.dateRange = 'Aug 1, 2026 – Aug 31, 2026',
  });
}
