class RequestModel {
  final String id;
  final String? tenantId;
  final String? tenantName;
  final String? propertyId;
  final String? propertyName;
  final String? unitId;
  final String? unitName;
  final String title;
  final String description;
  final String priority;
  final String type;
  final String status;
  final bool enabled;
  final bool isArchived;
  final List<String> images;
  final String createdAt;

  RequestModel({
    required this.id,
    this.tenantId,
    this.tenantName,
    this.propertyId,
    this.propertyName,
    this.unitId,
    this.unitName,
    required this.title,
    required this.description,
    this.priority = 'Medium',
    this.type = 'General',
    this.status = 'Pending',
    this.enabled = true,
    this.isArchived = false,
    this.images = const [],
    this.createdAt = '',
  });

  factory RequestModel.fromJson(Map<String, dynamic> json) {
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
    final stat = json['status']?.toString() ?? 'Pending';

    List<String> imgList = [];
    if (json['filenames'] is List) {
      imgList = (json['filenames'] as List).map((e) => e.toString()).toList();
    }

    return RequestModel(
      id: json['id']?.toString() ?? '',
      tenantId: json['tenantId']?.toString(),
      tenantName: tName,
      propertyId: json['propertyId']?.toString(),
      propertyName: pName,
      unitId: json['unitId']?.toString(),
      unitName: uName,
      title: json['name']?.toString() ?? json['title']?.toString() ?? 'Maintenance Request',
      description: json['description']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'Medium',
      type: json['type']?.toString() ?? 'Plumbing',
      status: stat,
      enabled: isEnabled,
      isArchived: json['deletedAt'] != null || json['isArchived'] == true,
      images: imgList,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenantId': tenantId,
      'name': title,
      'propertyId': propertyId,
      'unitId': unitId,
      'description': description,
      'priority': priority,
      'type': type,
      'status': status,
      'filenames': images,
    };
  }
}

class RequestStatsSummary {
  final int totalRequests;
  final int activeRequests;
  final int inactiveRequests;

  const RequestStatsSummary({
    this.totalRequests = 0,
    this.activeRequests = 0,
    this.inactiveRequests = 0,
  });
}
