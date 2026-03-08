import '../models/models.dart';
import '../providers/providers.dart';

class OrderRepository {
  final OrderProvider _orderProvider = OrderProvider();

  /// الحصول على جميع الطلبات
  Future<ApiResponse<List<OrderModel>>> getAllOrders({String? status}) async {
    return await _orderProvider.getAllOrders(status: status);
  }

  /// الحصول على طلب بالـ ID
  Future<ApiResponse<OrderModel>> getOrderById(String id) async {
    return await _orderProvider.getOrderById(id);
  }

  /// الحصول على الطلبات المتاحة (للسائقين)
  Future<ApiResponse<List<OrderModel>>> getAvailableOrders({String? orderType}) async {
    return await _orderProvider.getAvailableOrders(orderType: orderType);
  }

  /// الحصول على طلبات السائق
  Future<ApiResponse<List<OrderModel>>> getDriverOrders({String? status}) async {
    return await _orderProvider.getDriverOrders(status: status);
  }

  /// تعيين سائق للطلب
  Future<ApiResponse<OrderModel>> assignDriver({
    required String orderId,
    required String driverId,
  }) async {
    return await _orderProvider.assignDriver(
      orderId: orderId,
      driverId: driverId,
    );
  }

  /// تحديث حالة الطلب
  Future<ApiResponse<OrderModel>> updateOrderStatus({
    required String orderId,
    required String status,
    String? driverId,
  }) async {
    return await _orderProvider.updateOrderStatus(
      orderId: orderId,
      status: status,
      driverId: driverId,
    );
  }

  /// بدء تنفيذ الطلب
  Future<ApiResponse<OrderModel>> startExecution(String orderId) async {
    return await _orderProvider.startExecution(orderId);
  }

  /// تحديث موقع السائق للطلب
  Future<ApiResponse<OrderModel>> updateDriverLocation({
    required String orderId,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    return await _orderProvider.updateDriverLocation(
      orderId: orderId,
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }

  /// بدء تتبع الموقع
  Future<ApiResponse<OrderModel>> startTracking(String orderId) async {
    return await _orderProvider.startTracking(orderId);
  }

  /// إيقاف تتبع الموقع
  Future<ApiResponse<OrderModel>> stopTracking(String orderId) async {
    return await _orderProvider.stopTracking(orderId);
  }

  /// إلغاء الطلب
  Future<ApiResponse<OrderModel>> cancelOrder(String orderId) async {
    return await _orderProvider.cancelOrder(orderId);
  }

  /// حذف الطلب
  Future<ApiResponse<void>> deleteOrder(String orderId) async {
    return await _orderProvider.deleteOrder(orderId);
  }

  /// الحصول على إحصائيات الطلبات
  Future<ApiResponse<List<OrderStatistics>>> getOrderStatistics() async {
    return await _orderProvider.getOrderStatistics();
  }

  /// تقييم الطلب
  Future<ApiResponse<OrderModel>> rateOrder({
    required String orderId,
    required double rating,
    String? comment,
  }) async {
    return await _orderProvider.rateOrder(
      orderId: orderId,
      rating: rating,
      comment: comment,
    );
  }

  /// إنشاء طلب جديد
  Future<ApiResponse<OrderModel>> createOrder({
    required String serviceId,
    required String vehicleId,
    required double latitude,
    required double longitude,
    required String address,
    String? orderType,
    DateTime? scheduledAt,
    String? notes,
  }) async {
    return await _orderProvider.createOrder(
      serviceId: serviceId,
      vehicleId: vehicleId,
      latitude: latitude,
      longitude: longitude,
      address: address,
      orderType: orderType,
      scheduledAt: scheduledAt,
      notes: notes,
    );
  }
}