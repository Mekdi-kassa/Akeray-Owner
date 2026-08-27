class LeaseModel {
  final String id;
  final String? ownerId;
  final String propertyId;
  final String unitId;
  final String tenantId;
  final String? tenantName;
  final String? propertyName;
  final String? unitName;
  final String startDate;
  final String endDate;
  final num rentAmount;
  final num? securityDeposit;
  final String paymentFrequency;
  final String status;
  final bool enabled;
  final bool isArchived;
  final String createdAt;

  LeaseModel({
    required this.id,
    this.ownerId,
    required this.propertyId,
    required this.unitId,
    required this.tenantId,
    this.tenantName,
    this.propertyName,
    this.unitName,
    required this.startDate,
    required this.endDate,
    required this.rentAmount,
    this.securityDeposit,
    this.paymentFrequency = 'Monthly',
    this.status = 'Active',
    this.enabled = true,
    this.isArchived = false,
    this.createdAt = '',
  });

  factory LeaseModel.fromJson(Map<String, dynamic> json) {
    String tName = 'Tenant';
    String pName = 'Property';
    String uName = 'Unit';

    if (json['tenant'] is Map<String, dynamic> && json['tenant']['name'] != null) {
      tName = json['tenant']['name'].toString();
    }
    if (json['unit'] is Map<String, dynamic>) {
      uName = json['unit']['name']?.toString() ?? 'Unit';
      if (json['unit']['property'] is Map<String, dynamic>) {
        pName = json['unit']['property']['name']?.toString() ?? 'Property';
      }
    }

    final isEnabled = json['enabled'] != false;
    final stat = json['status']?.toString() ?? (isEnabled ? 'Active' : 'Terminated');

    return LeaseModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['ownerId']?.toString(),
      propertyId: json['propertyId']?.toString() ?? '',
      unitId: json['unitId']?.toString() ?? '',
      tenantId: json['tenantId']?.toString() ?? '',
      tenantName: tName,
      propertyName: pName,
      unitName: uName,
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
      rentAmount: json['rentAmount'] is num
          ? json['rentAmount']
          : (json['amount'] is num ? json['amount'] : 0),
      securityDeposit: json['securityDeposit'] is num ? json['securityDeposit'] : null,
      paymentFrequency: json['paymentFrequency']?.toString() ?? 'Monthly',
      status: stat,
      enabled: isEnabled,
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'propertyId': propertyId,
      'unitId': unitId,
      'tenantId': tenantId,
      'startDate': startDate,
      'endDate': endDate,
      'rentAmount': rentAmount,
      'securityDeposit': securityDeposit,
      'paymentFrequency': paymentFrequency,
      'status': status,
      'enabled': enabled,
    };
  }
}

class LeaseStatsSummary {
  final int totalLeases;
  final int pendingLeases;
  final int activeLeases;
  final int expiredLeases;
  final int terminatedLeases;

  const LeaseStatsSummary({
    this.totalLeases = 0,
    this.pendingLeases = 0,
    this.activeLeases = 0,
    this.expiredLeases = 0,
    this.terminatedLeases = 0,
  });
}
