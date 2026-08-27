class ManagementFeeIncreaseModel {
  final String id;
  final String? leaseId;
  final num increaseAmount;
  final num? increasePercentage;
  final String reasonForIncrease;
  final String increaseDate;
  final bool notifyTenant;
  final String? notes;
  final String status;
  final String createdAt;

  ManagementFeeIncreaseModel({
    required this.id,
    this.leaseId,
    required this.increaseAmount,
    this.increasePercentage,
    required this.reasonForIncrease,
    required this.increaseDate,
    this.notifyTenant = true,
    this.notes,
    this.status = 'Pending',
    this.createdAt = '',
  });

  factory ManagementFeeIncreaseModel.fromJson(Map<String, dynamic> json) {
    return ManagementFeeIncreaseModel(
      id: json['id']?.toString() ?? '',
      leaseId: json['leaseId']?.toString(),
      increaseAmount: json['increaseAmount'] is num ? json['increaseAmount'] : 0,
      increasePercentage: json['increasePercentage'] is num ? json['increasePercentage'] : null,
      reasonForIncrease: json['reasonForIncrease']?.toString() ?? '',
      increaseDate: json['increaseDate']?.toString() ?? '',
      notifyTenant: json['notifyTenant'] != false,
      notes: json['notes']?.toString(),
      status: json['status']?.toString() ?? 'Pending',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'leaseId': leaseId,
      'increaseAmount': increaseAmount,
      'increasePercentage': increasePercentage,
      'reasonForIncrease': reasonForIncrease,
      'increaseDate': increaseDate,
      'notifyTenant': notifyTenant,
      'notes': notes,
      'status': status,
    };
  }
}
