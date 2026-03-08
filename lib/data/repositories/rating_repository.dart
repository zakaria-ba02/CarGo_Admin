import '../models/models.dart';
import '../providers/providers.dart';

class RatingRepository {
  final RatingProvider _ratingProvider = RatingProvider();

  /// جلب تقييمات خدمة معينة
  Future<ApiResponse<List<RatingModel>>> getRatingsByService(String serviceId) async {
    return await _ratingProvider.getRatingsByService(serviceId);
  }

  /// جلب متوسط تقييم خدمة
  Future<ApiResponse<double>> getAverageRatingForService(String serviceId) async {
    return await _ratingProvider.getAverageRatingForService(serviceId);
  }

  /// جلب توزيع التقييمات لخدمة
  Future<ApiResponse<Map<int, int>>> getRatingDistribution(String serviceId) async {
    return await _ratingProvider.getRatingDistribution(serviceId);
  }

  /// حذف تقييم
  Future<ApiResponse<void>> deleteRating(String ratingId) async {
    return await _ratingProvider.deleteRating(ratingId);
  }
}