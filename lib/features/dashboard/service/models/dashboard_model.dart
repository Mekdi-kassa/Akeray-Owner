class ActivityItem {
  final String id;
  final String action;
  final String modelName;
  final String? modelId;
  final String createdAt;
  final String userName;

  ActivityItem({
    required this.id,
    required this.action,
    required this.modelName,
    this.modelId,
    required this.createdAt,
    required this.userName,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> json) {
    String name = 'Owner';
    if (json['user'] is Map<String, dynamic> && json['user']['name'] != null) {
      name = json['user']['name'].toString();
    }
    return ActivityItem(
      id: json['id']?.toString() ?? '',
      action: json['action']?.toString() ?? 'Activity',
      modelName: json['modelName']?.toString() ?? 'Record',
      modelId: json['modelId']?.toString(),
      createdAt: json['createdAt']?.toString() ?? '',
      userName: name,
    );
  }
}

class UpcomingPaymentItem {
  final String id;
  final String leaseName;
  final String tenantName;
  final String paymentDueDate;
  final num rentAmount;
  final String? propertyName;
  final String? unitName;
  final String status;

  UpcomingPaymentItem({
    required this.id,
    required this.leaseName,
    required this.tenantName,
    required this.paymentDueDate,
    required this.rentAmount,
    this.propertyName,
    this.unitName,
    this.status = 'Upcoming',
  });

  factory UpcomingPaymentItem.fromJson(Map<String, dynamic> json) {
    String tName = 'Tenant';
    String lName = 'Lease';
    String pName = '';
    String uName = '';

    if (json['tenant'] is Map<String, dynamic>) {
      tName = json['tenant']['name']?.toString() ?? 'Tenant';
    }
    if (json['unit'] is Map<String, dynamic>) {
      uName = json['unit']['name']?.toString() ?? '';
      if (json['unit']['property'] is Map<String, dynamic>) {
        pName = json['unit']['property']['name']?.toString() ?? '';
      }
    }
    if (pName.isNotEmpty && uName.isNotEmpty) {
      lName = '$pName - $uName';
    } else if (json['id'] != null) {
      lName = 'LSE-${json['id'].toString().substring(0, 6).toUpperCase()}';
    }

    return UpcomingPaymentItem(
      id: json['id']?.toString() ?? '',
      leaseName: lName,
      tenantName: tName,
      paymentDueDate: json['dueDate']?.toString() ?? json['endDate']?.toString() ?? '',
      rentAmount: json['amount'] is num
          ? json['amount']
          : (json['rentAmount'] is num ? json['rentAmount'] : 0),
      propertyName: pName,
      unitName: uName,
      status: json['status']?.toString() ?? 'Upcoming',
    );
  }
}

class DashboardStats {
  final int totalProperties;
  final int totalUnits;
  final int occupiedUnits;
  final int vacantUnits;
  final int totalTenants;
  final int activeLeases;
  final num pricePerMonth;
  final num totalRevenue;
  final List<ActivityItem> recentActivities;
  final List<UpcomingPaymentItem> upcomingPayments;

  DashboardStats({
    this.totalProperties = 0,
    this.totalUnits = 0,
    this.occupiedUnits = 0,
    this.vacantUnits = 0,
    this.totalTenants = 0,
    this.activeLeases = 0,
    this.pricePerMonth = 0,
    this.totalRevenue = 0,
    this.recentActivities = const [],
    this.upcomingPayments = const [],
  });

  double get occupancyRate {
    if (totalUnits == 0) return 0.0;
    return (occupiedUnits / totalUnits) * 100;
  }
}
