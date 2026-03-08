import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../utils/constants.dart';
import '../models/models.dart';
import 'api_client.dart';

class RatingProvider {
  final ApiClient _client = ApiClient.instance;

  // ═══════════════════════════════════════════════════════════════
  // جلب تقييمات خدمة معينة
  Future<ApiResponse<List<RatingModel>>> getRatingsByService(String serviceId) async {
    try {
      if (kDebugMode) {
        print('⭐ [RatingProvider] GET ${ApiEndpoints.ratingsByService(serviceId)}');
      }

      final response = await _client.get(ApiEndpoints.ratingsByService(serviceId));

      if (kDebugMode) {
        print('⭐ [RatingProvider] Response type: ${response.data.runtimeType}');
        print('⭐ [RatingProvider] Response: ${response.data}');
      }

      List<dynamic> ratingsData;
      if (response.data is List) {
        ratingsData = response.data as List;
      } else if (response.data is Map && response.data['data'] is List) {
        ratingsData = response.data['data'] as List;
      } else if (response.data is Map && response.data['ratings'] is List) {
        ratingsData = response.data['ratings'] as List;
      } else {
        if (kDebugMode) {
          print('⭐ [RatingProvider] Unexpected format, returning empty list');
        }
        return ApiResponse.success(data: <RatingModel>[]);
      }

      final ratings = ratingsData.map((json) => RatingModel.fromJson(json)).toList();

      if (kDebugMode) {
        print('⭐ [RatingProvider] Parsed ${ratings.length} ratings');
      }

      return ApiResponse.success(data: ratings);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ [RatingProvider] DioError ${e.response?.statusCode}: ${e.response?.data}');
      }
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      if (kDebugMode) {
        print('❌ [RatingProvider] Error: $e');
      }
      return ApiResponse.error(message: 'حدث خطأ غير متوقع: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب متوسط تقييم خدمة
  Future<ApiResponse<double>> getAverageRatingForService(String serviceId) async {
    try {
      if (kDebugMode) {
        print('⭐ [RatingProvider] GET ${ApiEndpoints.avgRatingForService(serviceId)}');
      }

      final response = await _client.get(ApiEndpoints.avgRatingForService(serviceId));

      if (kDebugMode) {
        print('⭐ [RatingProvider] Average response: ${response.data}');
      }

      double avg = 0.0;
      if (response.data is Map) {
        avg = (response.data['averageRating'] ?? response.data['avgRating'] ?? 0).toDouble();
      } else if (response.data is num) {
        avg = (response.data as num).toDouble();
      }

      return ApiResponse.success(data: avg);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ [RatingProvider] Average error ${e.response?.statusCode}: ${e.response?.data}');
      }
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      if (kDebugMode) {
        print('❌ [RatingProvider] Average error: $e');
      }
      return ApiResponse.error(message: 'حدث خطأ غير متوقع: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // جلب توزيع التقييمات لخدمة
  Future<ApiResponse<Map<int, int>>> getRatingDistribution(String serviceId) async {
    try {
      if (kDebugMode) {
        print('⭐ [RatingProvider] GET ${ApiEndpoints.ratingDistribution(serviceId)}');
      }

      final response = await _client.get(ApiEndpoints.ratingDistribution(serviceId));

      if (kDebugMode) {
        print('⭐ [RatingProvider] Distribution response: ${response.data}');
      }

      final Map<int, int> distribution = {};

      List<dynamic> distData;
      if (response.data is List) {
        distData = response.data as List;
      } else if (response.data is Map && response.data['data'] is List) {
        distData = response.data['data'] as List;
      } else {
        return ApiResponse.success(data: distribution);
      }

      for (var item in distData) {
        final rawId = item['_id'];
        final rawCount = item['count'];
        if (rawId != null && rawCount != null) {
          final id = rawId is int ? rawId : (rawId is double ? rawId.toInt() : int.tryParse(rawId.toString()) ?? 0);
          final count = rawCount is int ? rawCount : (rawCount is double ? rawCount.toInt() : int.tryParse(rawCount.toString()) ?? 0);
          distribution[id] = count;
        }
      }

      return ApiResponse.success(data: distribution);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ [RatingProvider] Distribution error ${e.response?.statusCode}: ${e.response?.data}');
      }
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      if (kDebugMode) {
        print('❌ [RatingProvider] Distribution error: $e');
      }
      return ApiResponse.error(message: 'حدث خطأ غير متوقع: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // حذف تقييم
  Future<ApiResponse<void>> deleteRating(String ratingId) async {
    try {
      final response = await _client.delete(ApiEndpoints.ratingById(ratingId));
      return ApiResponse.success(message: response.data['message']);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  String _getErrorMessage(DioException e) {
    if (e.response?.data != null && e.response?.data['message'] != null) {
      return e.response?.data['message'];
    }
    return 'حدث خطأ في الاتصال';
  }
}