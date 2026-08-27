class BillingModel {
  final String id;
  final String? ownerId;
  final String ownerName;
  final num amount;
  final String paymentDate;
  final String? paymentProofUrl;
  final String? receiptUrl;
  final String status;
  final String paymentMethod;
  final bool isArchived;
  final String createdAt;

  BillingModel({
    required this.id,
    this.ownerId,
    required this.ownerName,
    required this.amount,
    required this.paymentDate,
    this.paymentProofUrl,
    this.receiptUrl,
    this.status = 'Success',
    this.paymentMethod = 'Manually',
    this.isArchived = false,
    this.createdAt = '',
  });

  factory BillingModel.fromJson(Map<String, dynamic> json, {String defaultOwnerName = 'Mekdelawit Kassa'}) {
    String oName = defaultOwnerName;
    if (json['owner'] is Map<String, dynamic> && json['owner']['name'] != null) {
      oName = json['owner']['name'].toString();
    }

    final stat = json['paymentStatus']?.toString() ?? json['status']?.toString() ?? 'Success';
    final proof = json['minioFile']?.toString() ?? json['file']?.toString() ?? json['filename']?.toString();
    final receipt = json['receipt']?.toString() ?? json['receiptFilename']?.toString();

    return BillingModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['ownerId']?.toString(),
      ownerName: oName,
      amount: json['amount'] is num ? json['amount'] : (num.tryParse(json['amount']?.toString() ?? '0') ?? 0),
      paymentDate: json['paymentDate']?.toString() ?? json['createdAt']?.toString() ?? '',
      paymentProofUrl: proof,
      receiptUrl: receipt,
      status: stat,
      paymentMethod: json['paymentMethod']?.toString() ?? 'Manually',
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}

class BillingStatsSummary {
  final int totalBillings;
  final int pendingBillings;
  final int successfulBillings;
  final int rejectedBillings;

  const BillingStatsSummary({
    this.totalBillings = 0,
    this.pendingBillings = 0,
    this.successfulBillings = 0,
    this.rejectedBillings = 0,
  });
}
