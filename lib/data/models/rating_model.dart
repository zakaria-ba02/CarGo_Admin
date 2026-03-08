import 'user_model.dart';

class RatingModel {
  final String? id;
  final String orderId;
  final String userId;
  final UserModel? user;
  final String? driverId;
  final String serviceId;
  final double rating;
  final String? comment;
  final List<String>? photos;
  final bool isAnonymous;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RatingModel({
    this.id,
    required this.orderId,
    required this.userId,
    this.user,
    this.driverId,
    required this.serviceId,
    required this.rating,
    this.comment,
    this.photos,
    this.isAnonymous = false,
    this.createdAt,
    this.updatedAt,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      orderId: json['orderId'] is Map
          ? json['orderId']['_id']?.toString() ?? ''
          : json['orderId']?.toString() ?? '',
      userId: json['userId'] is Map
          ? json['userId']['_id']?.toString() ?? ''
          : json['userId']?.toString() ?? '',
      user: json['userId'] is Map
          ? UserModel.fromJson(json['userId'])
          : null,
      driverId: json['driverId'] is Map
          ? json['driverId']['_id']?.toString()
          : json['driverId']?.toString(),
      serviceId: json['serviceId'] is Map
          ? json['serviceId']['_id']?.toString() ?? ''
          : json['serviceId']?.toString() ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'],
      photos: json['photos'] != null
          ? List<String>.from(json['photos'])
          : null,
      isAnonymous: json['isAnonymous'] ?? false,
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
      'orderId': orderId,
      'userId': userId,
      if (driverId != null) 'driverId': driverId,
      'serviceId': serviceId,
      'rating': rating,
      if (comment != null) 'comment': comment,
      if (photos != null) 'photos': photos,
      'isAnonymous': isAnonymous,
    };
  }

  String get displayName => isAnonymous ? 'مستخدم مجهول' : (user?.name ?? 'مستخدم');
}