import 'user_model.dart';

class VehicleModel {
  final String? id;
  final String userId;
  final String plateNumber;
  final String make;
  final String model;
  final String fuelType;
  final LocationModel? location;
  final bool isActive;
  final DateTime? registrationExpiry;
  final int totalMaintenance;
  final DateTime? lastServiceDate;
  final String? insuranceProvider;
  final DateTime? insuranceExpiry;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  VehicleModel({
    this.id,
    required this.userId,
    required this.plateNumber,
    required this.make,
    required this.model,
    required this.fuelType,
    this.location,
    this.isActive = true,
    this.registrationExpiry,
    this.totalMaintenance = 0,
    this.lastServiceDate,
    this.insuranceProvider,
    this.insuranceExpiry,
    this.createdAt,
    this.updatedAt,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      userId: json['userId'] is Map
          ? json['userId']['_id']?.toString() ?? ''
          : json['userId']?.toString() ?? '',
      plateNumber: json['plateNumber'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      fuelType: json['fuelType'] ?? 'sedan',
      location: json['location'] != null
          ? LocationModel.fromJson(json['location'])
          : null,
      isActive: json['isActive'] ?? true,
      registrationExpiry: json['registrationExpiry'] != null
          ? DateTime.tryParse(json['registrationExpiry'])
          : null,
      totalMaintenance: json['totalMaintenance'] ?? 0,
      lastServiceDate: json['lastServiceDate'] != null
          ? DateTime.tryParse(json['lastServiceDate'])
          : null,
      insuranceProvider: json['insuranceProvider'],
      insuranceExpiry: json['insuranceExpiry'] != null
          ? DateTime.tryParse(json['insuranceExpiry'])
          : null,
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
      'userId': userId,
      'plateNumber': plateNumber,
      'make': make,
      'model': model,
      'fuelType': fuelType,
      if (location != null) 'location': location!.toJson(),
      'isActive': isActive,
      if (registrationExpiry != null)
        'registrationExpiry': registrationExpiry!.toIso8601String(),
      if (lastServiceDate != null)
        'lastServiceDate': lastServiceDate!.toIso8601String(),
      if (insuranceProvider != null) 'insuranceProvider': insuranceProvider,
      if (insuranceExpiry != null)
        'insuranceExpiry': insuranceExpiry!.toIso8601String(),
    };
  }

  VehicleModel copyWith({
    String? id,
    String? userId,
    String? plateNumber,
    String? make,
    String? model,
    String? fuelType,
    LocationModel? location,
    bool? isActive,
    DateTime? registrationExpiry,
    int? totalMaintenance,
    DateTime? lastServiceDate,
    String? insuranceProvider,
    DateTime? insuranceExpiry,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      plateNumber: plateNumber ?? this.plateNumber,
      make: make ?? this.make,
      model: model ?? this.model,
      fuelType: fuelType ?? this.fuelType,
      location: location ?? this.location,
      isActive: isActive ?? this.isActive,
      registrationExpiry: registrationExpiry ?? this.registrationExpiry,
      totalMaintenance: totalMaintenance ?? this.totalMaintenance,
      lastServiceDate: lastServiceDate ?? this.lastServiceDate,
      insuranceProvider: insuranceProvider ?? this.insuranceProvider,
      insuranceExpiry: insuranceExpiry ?? this.insuranceExpiry,
    );
  }

  String get displayName => '$make $model';
  String get fullInfo => '$make $model - $plateNumber';
}