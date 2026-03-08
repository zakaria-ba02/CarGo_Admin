import 'package:dio/dio.dart';
import '../../utils/constants.dart';
import '../models/models.dart';
import 'api_client.dart';

class NotificationProvider {
  final ApiClient _client = ApiClient.instance;

  Future<ApiResponse<NotificationModel>> createNotification({
    required String userId,
    required String title,
    required String message,
    String? orderId,
    String? type,
  }) async {
    try {
      final data = <String, dynamic>{
        'userId': userId,
        'title': title,
        'message': message,
      };
      if (orderId != null) data['orderId'] = orderId;
      if (type != null) data['type'] = type;

      final response = await _client.post(ApiEndpoints.notifications, data: data);
      return ApiResponse.success(data: NotificationModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<List<NotificationModel>>> getUserNotifications(String userId, {int limit = 20}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.userNotifications(userId),
        queryParameters: {'limit': limit},
      );
      final notifications = (response.data as List).map((json) => NotificationModel.fromJson(json)).toList();
      return ApiResponse.success(data: notifications);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<List<NotificationModel>>> getUnreadNotifications(String userId) async {
    try {
      final response = await _client.get(ApiEndpoints.unreadNotifications(userId));
      final notifications = (response.data as List).map((json) => NotificationModel.fromJson(json)).toList();
      return ApiResponse.success(data: notifications);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<int>> getUnreadCount(String userId) async {
    try {
      final response = await _client.get(ApiEndpoints.unreadCount(userId));
      return ApiResponse.success(data: response.data['unreadCount'] ?? 0);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<NotificationModel>> markAsRead(String notificationId) async {
    try {
      final response = await _client.put(ApiEndpoints.markAsRead(notificationId));
      return ApiResponse.success(data: NotificationModel.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<int>> markAllAsRead(String userId) async {
    try {
      final response = await _client.put(ApiEndpoints.markAllAsRead(userId));
      return ApiResponse.success(data: response.data['modifiedCount'] ?? 0);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<void>> deleteNotification(String notificationId) async {
    try {
      final response = await _client.delete(ApiEndpoints.deleteNotification(notificationId));
      return ApiResponse.success(message: response.data['message']);
    } on DioException catch (e) {
      return ApiResponse.error(message: _getErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error(message: 'حدث خطأ غير متوقع');
    }
  }

  Future<ApiResponse<int>> deleteAllUserNotifications(String userId) async {
    try {
      final response = await _client.delete(ApiEndpoints.deleteAllNotifications(userId));
      return ApiResponse.success(data: response.data['deletedCount'] ?? 0);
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