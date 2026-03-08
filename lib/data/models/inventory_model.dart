class InventoryModel {
  final String? id;
  final String name;
  final String itemType;
  final int quantity;
  final String unit;
  final double unitPrice;
  final String? description;
  final int minStockLevel;
  final int? maxStockLevel;
  final bool isActive;
  final DateTime? lastRestockDate;
  final String? supplierId;
  final int totalUsed;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  InventoryModel({
    this.id,
    required this.name,
    required this.itemType,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    this.description,
    required this.minStockLevel,
    this.maxStockLevel,
    this.isActive = true,
    this.lastRestockDate,
    this.supplierId,
    this.totalUsed = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      name: json['name'] ?? '',
      itemType: json['itemType'] ?? 'other',
      quantity: json['quantity'] ?? 0,
      unit: json['unit'] ?? '',
      unitPrice: (json['unitPrice'] ?? 0).toDouble(),
      description: json['description'],
      minStockLevel: json['minStockLevel'] ?? 0,
      maxStockLevel: json['maxStockLevel'],
      isActive: json['isActive'] ?? true,
      lastRestockDate: json['lastRestockDate'] != null
          ? DateTime.tryParse(json['lastRestockDate'])
          : null,
      supplierId: json['supplierId'],
      totalUsed: json['totalUsed'] ?? 0,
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
      'itemType': itemType,
      'quantity': quantity,
      'unit': unit,
      'unitPrice': unitPrice,
      if (description != null) 'description': description,
      'minStockLevel': minStockLevel,
      if (maxStockLevel != null) 'maxStockLevel': maxStockLevel,
      'isActive': isActive,
      if (supplierId != null) 'supplierId': supplierId,
    };
  }

  InventoryModel copyWith({
    String? id,
    String? name,
    String? itemType,
    int? quantity,
    String? unit,
    double? unitPrice,
    String? description,
    int? minStockLevel,
    int? maxStockLevel,
    bool? isActive,
    DateTime? lastRestockDate,
    String? supplierId,
    int? totalUsed,
  }) {
    return InventoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      itemType: itemType ?? this.itemType,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      description: description ?? this.description,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      maxStockLevel: maxStockLevel ?? this.maxStockLevel,
      isActive: isActive ?? this.isActive,
      lastRestockDate: lastRestockDate ?? this.lastRestockDate,
      supplierId: supplierId ?? this.supplierId,
      totalUsed: totalUsed ?? this.totalUsed,
    );
  }

  bool get isLowStock => quantity <= minStockLevel;
  bool get isFuel => itemType == 'fuel';
  bool get isOil => itemType == 'oil';
  bool get isBattery => itemType == 'battery';
  bool get isTires => itemType == 'tires';
  double get totalValue => quantity * unitPrice;
}

class InventorySummary {
  final int totalItems;
  final int lowStockItems;
  final double totalValue;

  InventorySummary({
    this.totalItems = 0,
    this.lowStockItems = 0,
    this.totalValue = 0,
  });

  factory InventorySummary.fromJson(Map<String, dynamic> json) {
    return InventorySummary(
      totalItems: json['totalItems'] ?? 0,
      lowStockItems: json['lowStockItems'] ?? 0,
      totalValue: (json['totalValue'] ?? 0).toDouble(),
    );
  }
}

class InventoryByType {
  final String itemType;
  final int count;
  final int totalQuantity;

  InventoryByType({
    required this.itemType,
    required this.count,
    required this.totalQuantity,
  });

  factory InventoryByType.fromJson(Map<String, dynamic> json) {
    return InventoryByType(
      itemType: json['_id'] ?? 'other',
      count: json['count'] ?? 0,
      totalQuantity: json['totalQuantity'] ?? 0,
    );
  }
}