import '../models/models.dart';
import '../providers/providers.dart';

class NotificationRepository {
  final NotificationProvider _notificationProvider = NotificationProvider();

  /// إنشاء إشعار جديد
  Future<ApiResponse<NotificationModel>> createNotification({
    required String userId,
    required String title,
    required String message,
    String? orderId,
    String? type,
  }) async {
    return await _notificationProvider.createNotification(
      userId: userId,
      title: title,
      message: message,
      orderId: orderId,
      type: type,
    );
  }

  /// الحصول على إشعارات المستخدم
  Future<ApiResponse<List<NotificationModel>>> getUserNotifications(
      String userId, {
        int limit = 20,
      }) async {
    return await _notificationProvider.getUserNotifications(userId, limit: limit);
  }

  /// الحصول على الإشعارات غير المقروءة
  Future<ApiResponse<List<NotificationModel>>> getUnreadNotifications(String userId) async {
    return await _notificationProvider.getUnreadNotifications(userId);
  }

  /// الحصول على عدد الإشعارات غير المقروءة
  Future<ApiResponse<int>> getUnreadCount(String userId) async {
    return await _notificationProvider.getUnreadCount(userId);
  }

  /// تحديد إشعار كمقروء
  Future<ApiResponse<NotificationModel>> markAsRead(String notificationId) async {
    return await _notificationProvider.markAsRead(notificationId);
  }

  /// تحديد جميع الإشعارات كمقروءة
  Future<ApiResponse<int>> markAllAsRead(String userId) async {
    return await _notificationProvider.markAllAsRead(userId);
  }

  /// حذف إشعار
  Future<ApiResponse<void>> deleteNotification(String notificationId) async {
    return await _notificationProvider.deleteNotification(notificationId);
  }

  /// حذف جميع إشعارات المستخدم
  Future<ApiResponse<int>> deleteAllUserNotifications(String userId) async {
    return await _notificationProvider.deleteAllUserNotifications(userId);
  }
}
