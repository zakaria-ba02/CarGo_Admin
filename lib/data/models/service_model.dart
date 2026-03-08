class ServiceModel {
  final String? id;
  final String name;
  final String? description;
  final double basePrice;
  final String serviceType;
  final String category;
  final bool isActive;
  final int estimatedDuration;
  final String? icon;
  final int orderCount;
  final double averageRating;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ServiceModel({
    this.id,
    required this.name,
    this.description,
    required this.basePrice,
    required this.serviceType,
    required this.category,
    this.isActive = true,
    this.estimatedDuration = 0,
    this.icon,
    this.orderCount = 0,
    this.averageRating = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      name: json['name'] ?? '',
      description: json['description'],
      basePrice: (json['basePrice'] ?? 0).toDouble(),
      serviceType: json['serviceType'] ?? '',
      category: json['category'] ?? '',
      isActive: json['isActive'] ?? true,
      estimatedDuration: json['estimatedDuration'] ?? 0,
      icon: json['icon'],
      orderCount: json['orderCount'] ?? 0,
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'name': name,
      if (description != null) 'description': description,
      'basePrice': basePrice,
      'serviceType': serviceType,
      'category': category,
      'isActive': isActive,
      'estimatedDuration': estimatedDuration,
      if (icon != null) 'icon': icon,
    };
  }

  ServiceModel copyWith({
    String? id,
    String? name,
    String? description,
    double? basePrice,
    String? serviceType,
    String? category,
    bool? isActive,
    int? estimatedDuration,
    String? icon,
    int? orderCount,
    double? averageRating,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      serviceType: serviceType ?? this.serviceType,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      icon: icon ?? this.icon,
      orderCount: orderCount ?? this.orderCount,
      averageRating: averageRating ?? this.averageRating,
    );
  }

  bool get isFuel => serviceType == 'fuel';
  bool get isCarWash => serviceType == 'car_wash';
  bool get isOilChange => serviceType == 'oil_change';
  bool get isBattery => serviceType == 'battery';
  bool get isTires => serviceType == 'tires';
}

class ServiceStatistics {
  final int totalServices;
  final double averagePrice;
  final int totalOrders;

  ServiceStatistics({
    this.totalServices = 0,
    this.averagePrice = 0,
    this.totalOrders = 0,
  });

  factory ServiceStatistics.fromJson(Map<String, dynamic> json) {
    return ServiceStatistics(
      totalServices: json['totalServices'] ?? 0,
      averagePrice: (json['averagePrice'] ?? 0).toDouble(),
      totalOrders: json['totalOrders'] ?? 0,
    );
  }
}