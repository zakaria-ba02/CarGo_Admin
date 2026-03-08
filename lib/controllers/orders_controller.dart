import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/repositories/repositories.dart';
import '../data/models/models.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class OrdersController extends GetxController {
  final OrderRepository _orderRepository = OrderRepository();
  final DriverRepository _driverRepository = DriverRepository();

  // Observable Variables
  final RxBool isLoading = false.obs;
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxList<OrderModel> filteredOrders = <OrderModel>[].obs;
  final RxList<DriverModel> availableDrivers = <DriverModel>[].obs;
  final Rx<OrderModel?> selectedOrder = Rx<OrderModel?>(null);

  // Filter
  final RxString selectedStatus = ''.obs;
  final RxList<OrderStatistics> statistics = <OrderStatistics>[].obs;

  // Status List
  final List<Map<String, String>> statusList = [
    {'value': '', 'label': 'الكل'},
    {'value': 'pending', 'label': 'في الانتظار'},
    {'value': 'accepted', 'label': 'مقبول'},
    {'value': 'on_the_way', 'label': 'في الطريق'},
    {'value': 'in_progress', 'label': 'قيد التنفيذ'},
    {'value': 'completed', 'label': 'مكتمل'},
    {'value': 'cancelled', 'label': 'ملغي'},
  ];

  @override
  void onInit() {
    super.onInit();
    loadOrders();
    loadStatistics();
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Orders
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadOrders() async {
    isLoading.value = true;

    final response = await _orderRepository.getAllOrders(
      status: selectedStatus.value.isNotEmpty ? selectedStatus.value : null,
    );

    if (response.success && response.data != null) {
      orders.value = response.data!;
      filteredOrders.value = response.data!;
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في تحميل الطلبات');
    }

    isLoading.value = false;
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Statistics
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadStatistics() async {
    final response = await _orderRepository.getOrderStatistics();
    if (response.success && response.data != null) {
      statistics.value = response.data!;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Filter Orders
  // ═══════════════════════════════════════════════════════════════
  void setStatusFilter(String status) {
    selectedStatus.value = status;
    if (status.isEmpty) {
      filteredOrders.value = orders;
    } else {
      filteredOrders.value = orders.where((o) => o.status == status).toList();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Get Order Details
  // ═══════════════════════════════════════════════════════════════
  Future<void> getOrderDetails(String orderId) async {
    isLoading.value = true;

    final response = await _orderRepository.getOrderById(orderId);

    if (response.success && response.data != null) {
      selectedOrder.value = response.data;
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في تحميل تفاصيل الطلب');
    }

    isLoading.value = false;
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Available Drivers
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadAvailableDrivers() async {
    final response = await _driverRepository.getAvailableDrivers();
    if (response.success && response.data != null) {
      availableDrivers.value = response.data!;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Assign Driver to Order
  // ═══════════════════════════════════════════════════════════════
  Future<void> assignDriver(String orderId, String driverId) async {
    Helpers.showLoadingDialog(message: 'جاري تعيين السائق...');

    final response = await _orderRepository.assignDriver(
      orderId: orderId,
      driverId: driverId,
    );

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      final index = orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        orders[index] = response.data!;
        setStatusFilter(selectedStatus.value);
      }
      if (selectedOrder.value?.id == orderId) {
        selectedOrder.value = response.data;
      }
      Get.back();
      Helpers.showSuccessSnackbar('تم تعيين السائق بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في تعيين السائق');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Update Order Status
  // ═══════════════════════════════════════════════════════════════
  Future<void> updateOrderStatus(String orderId, String status) async {
    Helpers.showLoadingDialog(message: 'جاري تحديث الحالة...');

    final response = await _orderRepository.updateOrderStatus(
      orderId: orderId,
      status: status,
    );

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      final index = orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        orders[index] = response.data!;
        setStatusFilter(selectedStatus.value);
      }
      if (selectedOrder.value?.id == orderId) {
        selectedOrder.value = response.data;
      }
      await loadStatistics();
      Helpers.showSuccessSnackbar('تم تحديث الحالة بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في تحديث الحالة');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Cancel Order
  // ═══════════════════════════════════════════════════════════════
  Future<void> cancelOrder(String orderId) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'إلغاء الطلب',
      message: 'هل أنت متأكد من إلغاء هذا الطلب؟',
      confirmText: 'إلغاء الطلب',
      confirmColor: Colors.red,
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(message: 'جاري إلغاء الطلب...');

    final response = await _orderRepository.cancelOrder(orderId);

    Helpers.hideLoadingDialog();

    if (response.success && response.data != null) {
      final index = orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        orders[index] = response.data!;
        setStatusFilter(selectedStatus.value);
      }
      await loadStatistics();
      Helpers.showSuccessSnackbar('تم إلغاء الطلب بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في إلغاء الطلب');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Delete Order
  // ═══════════════════════════════════════════════════════════════
  Future<void> deleteOrder(String orderId) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'حذف الطلب',
      message: 'هل أنت متأكد من حذف هذا الطلب نهائياً؟',
      confirmText: 'حذف',
      confirmColor: Colors.red,
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(message: 'جاري الحذف...');

    final response = await _orderRepository.deleteOrder(orderId);

    Helpers.hideLoadingDialog();

    if (response.success) {
      orders.removeWhere((o) => o.id == orderId);
      setStatusFilter(selectedStatus.value);
      await loadStatistics();
      Helpers.showSuccessSnackbar('تم حذف الطلب بنجاح');
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في حذف الطلب');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Get Statistics by Status
  // ═══════════════════════════════════════════════════════════════
  int getCountByStatus(String status) {
    final stat = statistics.firstWhereOrNull((s) => s.status == status);
    return stat?.count ?? 0;
  }

  double getTotalAmountByStatus(String status) {
    final stat = statistics.firstWhereOrNull((s) => s.status == status);
    return stat?.totalAmount ?? 0;
  }

  int get totalOrders => statistics.fold(0, (sum, s) => sum + s.count);

  // ✅ الإيرادات تُحتسب فقط من الطلبات المكتملة
  double get totalRevenue {
    final completedStat = statistics.firstWhereOrNull((s) => s.status == 'completed');
    return completedStat?.totalAmount ?? 0.0;
  }
}