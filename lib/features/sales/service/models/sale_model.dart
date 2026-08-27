class SaleModel {
  final String id;
  final String buyerName;
  final String buyerPhone;
  final String? propertyId;
  final String propertyName;
  final String? unitId;
  final String unitName;
  final num amount;
  final String soldAt;
  final String notes;
  final String status;
  final bool isArchived;
  final String createdAt;

  SaleModel({
    required this.id,
    required this.buyerName,
    required this.buyerPhone,
    this.propertyId,
    this.propertyName = 'Property',
    this.unitId,
    this.unitName = 'Unit',
    required this.amount,
    required this.soldAt,
    this.notes = '',
    this.status = 'Completed',
    this.isArchived = false,
    this.createdAt = '',
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    String pName = 'Property';
    String uName = 'Unit';

    if (json['unit'] is Map<String, dynamic>) {
      uName = json['unit']['name']?.toString() ?? 'Unit';
      if (json['unit']['property'] is Map<String, dynamic>) {
        pName = json['unit']['property']['name']?.toString() ?? 'Property';
      }
    } else if (json['property'] is Map<String, dynamic>) {
      pName = json['property']['name']?.toString() ?? 'Property';
    }

    final stat = json['status']?.toString() ?? 'Completed';
    final amt = json['amount'] is num
        ? json['amount']
        : (num.tryParse(json['amount']?.toString() ?? '0') ?? 0);

    return SaleModel(
      id: json['id']?.toString() ?? '',
      buyerName: json['buyerName']?.toString() ?? 'Buyer',
      buyerPhone: json['buyerPhone']?.toString() ?? '',
      propertyId: json['propertyId']?.toString(),
      propertyName: pName,
      unitId: json['unitId']?.toString(),
      unitName: uName,
      amount: amt,
      soldAt: json['soldAt']?.toString() ?? json['createdAt']?.toString() ?? '',
      notes: json['notes']?.toString() ?? json['description']?.toString() ?? '',
      status: stat,
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'buyerName': buyerName,
      'buyerPhone': buyerPhone,
      'propertyId': propertyId,
      'unitId': unitId,
      'amount': amount,
      'soldAt': soldAt,
      'notes': notes,
    };
  }
}

class SaleStatsSummary {
  final int totalSales;

  const SaleStatsSummary({
    this.totalSales = 0,
  });
}
