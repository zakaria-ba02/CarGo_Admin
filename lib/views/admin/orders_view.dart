import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/orders_controller.dart';
import '../../data/models/models.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../widgets/custom_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('إدارة الطلبات'),
        actions: [
          IconButton(
            onPressed: () {
              controller.loadOrders();
              controller.loadStatistics();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsHeader(),
          _buildStatusFilter(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const LoadingState(message: 'جاري التحميل...');
              }
              if (controller.filteredOrders.isEmpty) {
                return const EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'لا توجد طلبات',
                  subtitle: 'ستظهر الطلبات هنا عند وصولها',
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  await controller.loadOrders();
                  await controller.loadStatistics();
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = controller.filteredOrders[index];
                    return _buildOrderCard(order, context);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader() {
    return Obx(() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      color: AppColors.white,
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              'الإجمالي',
              controller.totalOrders.toString(),
              AppColors.primaryBlue,
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.divider),
          Expanded(
            child: _buildStatItem(
              'معلقة',
              controller.getCountByStatus('pending').toString(),
              AppColors.warning,
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.divider),
          Expanded(
            child: _buildStatItem(
              'مكتملة',
              controller.getCountByStatus('completed').toString(),
              AppColors.success,
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.divider),
          Expanded(
            child: _buildStatItem(
              'الإيرادات',
              Helpers.formatCurrency(controller.totalRevenue),
              AppColors.primaryGreen,
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: AppColors.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Obx(() => Row(
          children: controller.statusList.map((status) {
            final isSelected = controller.selectedStatus.value == status['value'];
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: FilterChip(
                label: Text(status['label']!),
                selected: isSelected,
                onSelected: (_) => controller.setStatusFilter(status['value']!),
                selectedColor: AppColors.primaryBlue.withOpacity(0.2),
                checkmarkColor: AppColors.primaryBlue,
              ),
            );
          }).toList(),
        )),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order, BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.getOrderStatusColor(order.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Helpers.getOrderStatusIcon(order.status),
                  color: AppColors.getOrderStatusColor(order.status),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.serviceName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(order.customerName, style: const TextStyle(color: AppColors.textMedium, fontSize: 13)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(status: order.status),
                  const SizedBox(height: 4),
                  Text(
                    Helpers.formatCurrency(order.totalPrice),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(child: _buildOrderInfoItem(Icons.directions_car, order.vehicleInfo)),
                const SizedBox(width: 8),
                Expanded(child: _buildOrderInfoItem(Icons.access_time, Helpers.timeAgo(order.createdAt))),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildOrderInfoItem(
                    Icons.person,
                    order.driverName.isNotEmpty ? order.driverName : 'غير معين',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildOrderActions(order, context),
        ],
      ),
    );
  }

  Widget _buildOrderInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMedium),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderActions(OrderModel order, BuildContext context) {
    return Row(
      children: [
        if (order.isPending) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showAssignDriverDialog(context, order),
              icon: const Icon(Icons.person_add, size: 18),
              label: const Text('تعيين سائق'),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.primaryBlue),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (order.canCancel)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => controller.cancelOrder(order.id!),
              icon: const Icon(Icons.cancel, size: 18),
              label: const Text('إلغاء'),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
            ),
          ),
        if (!order.isPending && !order.canCancel)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showOrderDetails(context, order),
              icon: const Icon(Icons.visibility, size: 18),
              label: const Text('التفاصيل'),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.primaryBlue),
            ),
          ),
      ],
    );
  }

  void _showAssignDriverDialog(BuildContext context, OrderModel order) async {
    await controller.loadAvailableDrivers();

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
                const Text('تعيين سائق', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 16),
            Obx(() {
              if (controller.availableDrivers.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.person_off, size: 48, color: AppColors.textLight),
                      SizedBox(height: 16),
                      Text('لا يوجد سائقين متاحين حالياً', style: TextStyle(color: AppColors.textMedium)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                itemCount: controller.availableDrivers.length,
                itemBuilder: (context, index) {
                  final driver = controller.availableDrivers[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                      child: Text(
                        driver.displayName.isNotEmpty ? driver.displayName[0].toUpperCase() : '?',
                        style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(driver.displayName),
                    subtitle: Row(
                      children: [
                        Icon(Icons.star, size: 14, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Text('${driver.rating}'),
                        const SizedBox(width: 12),
                        Text('${driver.totalTrips} رحلة'),
                      ],
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => controller.assignDriver(order.id!, driver.id!),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
                      child: const Text('تعيين'),
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showOrderDetails(BuildContext context, OrderModel order) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('تفاصيل الطلب', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 24),
              _buildDetailRow('الخدمة', order.serviceName),
              _buildDetailRow('العميل', order.customerName),
              _buildDetailRow('السائق', order.driverName.isNotEmpty ? order.driverName : 'غير معين'),
              _buildDetailRow('المركبة', order.vehicleInfo),
              _buildDetailRow('السعر', Helpers.formatCurrency(order.totalPrice)),
              _buildDetailRow('الحالة', Helpers.getOrderStatusText(order.status)),
              _buildDetailRow('تاريخ الإنشاء', Helpers.formatDateTime(order.createdAt)),
              if (order.completedAt != null)
                _buildDetailRow('تاريخ الإكمال', Helpers.formatDateTime(order.completedAt)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: AppColors.textMedium)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}