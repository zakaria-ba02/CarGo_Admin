import 'package:get/get.dart';
import '../data/repositories/repositories.dart';
import '../data/models/models.dart';
import '../utils/helpers.dart';

class AdminDashboardController extends GetxController {
  final UserRepository _userRepository = UserRepository();
  final DriverRepository _driverRepository = DriverRepository();
  final OrderRepository _orderRepository = OrderRepository();
  final ServiceRepository _serviceRepository = ServiceRepository();
  final InventoryRepository _inventoryRepository = InventoryRepository();

  // Observable Variables
  final RxBool isLoading = false.obs;
  final RxList<UserModel> pendingDriverRequests = <UserModel>[].obs;
  final RxList<OrderModel> recentOrders = <OrderModel>[].obs;
  final RxList<InventoryModel> lowStockItems = <InventoryModel>[].obs;

  // Statistics
  final Rx<DriverStatistics?> driverStats = Rx<DriverStatistics?>(null);
  final RxList<OrderStatistics> orderStats = <OrderStatistics>[].obs;
  final Rx<InventorySummary?> inventorySummary = Rx<InventorySummary?>(null);
  final Rx<ServiceStatistics?> serviceStats = Rx<ServiceStatistics?>(null);

  // Counts
  final RxInt totalOrders = 0.obs;
  final RxInt pendingOrders = 0.obs;
  final RxInt completedOrders = 0.obs;
  final RxDouble totalRevenue = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  // ═══════════════════════════════════════════════════════════════
  // Load All Dashboard Data
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadDashboardData() async {
    isLoading.value = true;

    await Future.wait([
      loadPendingDriverRequests(),
      loadDriverStatistics(),
      loadOrderStatistics(),
      loadRecentOrders(),
      loadInventorySummary(),
      loadLowStockItems(),
      loadServiceStatistics(),
    ]);

    isLoading.value = false;
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Pending Driver Requests
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadPendingDriverRequests() async {
    final response = await _userRepository.getPendingDriverRequests();
    if (response.success && response.data != null) {
      pendingDriverRequests.value = response.data!;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Approve Driver Request
  // ═══════════════════════════════════════════════════════════════
  Future<void> approveDriverRequest(String userId) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'الموافقة على السائق',
      message: 'هل تريد الموافقة على طلب السائق؟',
      confirmText: 'موافقة',
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(message: 'جاري المعالجة...');

    final response = await _userRepository.approveDriverRequest(userId);

    Helpers.hideLoadingDialog();

    if (response.success) {
      Helpers.showSuccessSnackbar('تمت الموافقة على السائق بنجاح');
      pendingDriverRequests.removeWhere((user) => user.id == userId);
      await loadDriverStatistics();
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في الموافقة');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Reject Driver Request
  // ═══════════════════════════════════════════════════════════════
  Future<void> rejectDriverRequest(String userId) async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'رفض الطلب',
      message: 'هل تريد رفض طلب السائق؟',
      confirmText: 'رفض',
      confirmColor: Helpers.showErrorSnackbar.runtimeType as dynamic,
    );

    if (confirm != true) return;

    Helpers.showLoadingDialog(message: 'جاري المعالجة...');

    final response = await _userRepository.rejectDriverRequest(userId);

    Helpers.hideLoadingDialog();

    if (response.success) {
      Helpers.showSuccessSnackbar('تم رفض طلب السائق');
      pendingDriverRequests.removeWhere((user) => user.id == userId);
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل في الرفض');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Driver Statistics
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadDriverStatistics() async {
    final response = await _driverRepository.getDriverStatistics();
    if (response.success && response.data != null) {
      driverStats.value = response.data;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Order Statistics
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadOrderStatistics() async {
    final response = await _orderRepository.getOrderStatistics();
    if (response.success && response.data != null) {
      orderStats.value = response.data!;

      // Calculate totals
      totalOrders.value = 0;
      pendingOrders.value = 0;
      completedOrders.value = 0;
      totalRevenue.value = 0;

      for (var stat in response.data!) {
        totalOrders.value += stat.count;

        // ✅ احتساب الإيرادات فقط من الطلبات المكتملة
        if (stat.status == 'completed') {
          completedOrders.value = stat.count;
          totalRevenue.value += stat.totalAmount;
        } else if (stat.status == 'pending') {
          pendingOrders.value = stat.count;
        }
        // ❌ الطلبات الملغاة لا تُحتسب في الإيرادات
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Recent Orders
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadRecentOrders() async {
    final response = await _orderRepository.getAllOrders();
    if (response.success && response.data != null) {
      recentOrders.value = response.data!.take(10).toList();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Inventory Summary
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadInventorySummary() async {
    final response = await _inventoryRepository.getInventorySummary();
    if (response.success && response.data != null) {
      inventorySummary.value = response.data;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Low Stock Items
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadLowStockItems() async {
    final response = await _inventoryRepository.getLowStockItems();
    if (response.success && response.data != null) {
      lowStockItems.value = response.data!;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Load Service Statistics
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadServiceStatistics() async {
    final response = await _serviceRepository.getServiceStatistics();
    if (response.success && response.data != null) {
      serviceStats.value = response.data;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Refresh
  // ═══════════════════════════════════════════════════════════════
  Future<void> refreshDashboard() async {
    await loadDashboardData();
  }
}