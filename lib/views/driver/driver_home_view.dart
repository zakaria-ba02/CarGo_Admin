import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/controllers.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';
import 'complete_order_view.dart';

class DriverHomeView extends GetView<DriverHomeController> {
  const DriverHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshData,
          child: CustomScrollView(
            slivers: [
              _buildHeader(),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildOnlineToggle(),
                    const SizedBox(height: 20),
                    _buildStatsCards(),
                    const SizedBox(height: 24),
                    _buildCurrentOrderSection(),
                    const SizedBox(height: 24),
                    _buildAvailableOrdersSection(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final authController = Get.find<AuthController>();

    return SliverAppBar(
      expandedHeight: 180,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.white,
      actions: [
        Obx(() => IconButtonWidget(
          icon: Icons.notifications_outlined,
          badge: controller.unreadCount.value > 0 ? '${controller.unreadCount.value}' : null,
          onTap: () => Get.toNamed(AppRoutes.driverNotifications),
        )),
        IconButton(
          onPressed: authController.logout,
          icon: const Icon(Icons.logout, color: AppColors.white),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Obx(() => CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.white.withOpacity(0.2),
                        child: Text(
                          authController.userName.isNotEmpty ? authController.userName[0].toUpperCase() : '?',
                          style: const TextStyle(color: AppColors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      )),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مرحباً ${authController.userName}',
                              style: const TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            Obx(() => Row(
                              children: [
                                StatusBadge(
                                  status: controller.driverStatus.value,
                                  isDriverStatus: true,
                                  isOrderStatus: false,
                                  fontSize: 11,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.star, color: AppColors.warning, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${controller.rating.toStringAsFixed(1)}',
                                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ],
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOnlineToggle() {
    return Obx(() => GradientCard(
      gradient: controller.isOnline.value ? AppColors.greenGradient : const LinearGradient(colors: [Color(0xFF6B7280), Color(0xFF4B5563)]),
      child: Row(
        children: [
          Icon(
            controller.isOnline.value ? Icons.wifi : Icons.wifi_off,
            color: AppColors.white,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.isOnline.value ? 'أنت متصل الآن' : 'أنت غير متصل',
                  style: const TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  controller.isOnline.value ? 'يمكنك استقبال الطلبات' : 'اضغط للاتصال',
                  style: TextStyle(color: AppColors.white.withOpacity(0.8), fontSize: 13),
                ),
              ],
            ),
          ),
          Switch(
            value: controller.isOnline.value,
            onChanged: (_) => controller.toggleOnlineStatus(),
            activeColor: AppColors.white,
            activeTrackColor: AppColors.white.withOpacity(0.3),
          ),
        ],
      ),
    ));
  }

  Widget _buildStatsCards() {
    return Obx(() => Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'الرحلات',
            '${controller.completedOrdersCount}',
            Icons.drive_eta_rounded,
            AppColors.primaryBlue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'الأرباح',
            Helpers.formatCurrency(controller.totalEarnings),
            Icons.account_balance_wallet_rounded,
            AppColors.primaryGreen,
          ),
        ),
      ],
    ));
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return CustomCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.textMedium, fontSize: 12)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentOrderSection() {
    return Obx(() {
      if (!controller.hasActiveOrder) return const SizedBox.shrink();

      final order = controller.currentOrder.value!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الطلب الحالي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 12),
          GradientCard(
            gradient: AppColors.bluePurpleGradient,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.assignment, color: AppColors.white, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(order.serviceName, style: const TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(order.customerName, style: TextStyle(color: AppColors.white.withOpacity(0.8))),
                        ],
                      ),
                    ),
                    StatusBadge(status: order.status),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildOrderInfo(Icons.directions_car, order.vehicleInfo),
                      _buildOrderInfo(Icons.attach_money, Helpers.formatCurrency(order.totalPrice)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // زر الخريطة - يظهر عند قبول الطلب أو بعده
                    if (order.isAccepted || order.isOnTheWay || order.isInProgress)
                      IconButton(
                        onPressed: () => Get.toNamed(AppRoutes.driverMap),
                        icon: const Icon(Icons.map, color: AppColors.white),
                        tooltip: 'عرض الخريطة',
                      ),
                    const SizedBox(width: 8),
                    if (order.isAccepted || order.isOnTheWay)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.startExecution(order.id!),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('بدء التنفيذ'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    if (order.isInProgress)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Get.to(() => CompleteOrderView(order: order)),
                          icon: const Icon(Icons.check_circle),
                          label: const Text('إكمال الطلب'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: AppColors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildOrderInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.white, size: 18),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildAvailableOrdersSection() {
    return Obx(() {
      if (!controller.isOnline.value) {
        return CustomCard(
          child: Column(
            children: [
              const Icon(Icons.wifi_off, size: 48, color: AppColors.textLight),
              const SizedBox(height: 12),
              const Text('أنت غير متصل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              const Text('اتصل لاستقبال الطلبات المتاحة', style: TextStyle(color: AppColors.textMedium)),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('الطلبات المتاحة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              if (controller.availableOrders.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${controller.availableOrders.length}',
                    style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (controller.availableOrders.isEmpty)
            const EmptyState(
              icon: Icons.inbox_rounded,
              title: 'لا توجد طلبات متاحة',
              subtitle: 'ستظهر الطلبات الجديدة هنا',
            )
          else
            ...controller.availableOrders.take(5).map((order) => CustomCard(
              margin: const EdgeInsets.only(bottom: 12),
              onTap: () => _showOrderDetails(order),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Helpers.getServiceTypeIcon(order.service?.serviceType ?? order.orderType), color: AppColors.primaryBlue, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.serviceName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(order.vehicleInfo, style: const TextStyle(color: AppColors.textMedium, fontSize: 13)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(Helpers.formatCurrency(order.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                      Text(Helpers.timeAgo(order.createdAt), style: const TextStyle(color: AppColors.textLight, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            )),
          if (controller.availableOrders.length > 5)
            Center(
              child: TextButton(
                onPressed: () => Get.toNamed(AppRoutes.driverOrders),
                child: const Text('عرض الكل'),
              ),
            ),
        ],
      );
    });
  }

  void _showOrderDetails(order) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('تفاصيل الطلب', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 20),
            _buildDetailItem('الخدمة', order.serviceName),
            _buildDetailItem('العميل', order.customerName),
            _buildDetailItem('المركبة', order.vehicleInfo),
            _buildDetailItem('السعر', Helpers.formatCurrency(order.totalPrice)),
            const SizedBox(height: 24),
            GradientButton(
              text: 'قبول الطلب',
              onPressed: () {
                Get.back();
                controller.acceptOrder(order.id!);
              },
              icon: Icons.check_circle,
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: AppColors.textMedium))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}