import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/driver_home_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../widgets/custom_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';

class DriverOrdersView extends GetView<DriverHomeController> {
  const DriverOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: AppBar(
          title: const Text('الطلبات'),
          bottom: const TabBar(
            indicatorColor: AppColors.primaryBlue,
            labelColor: AppColors.primaryBlue,
            unselectedLabelColor: AppColors.textMedium,
            tabs: [
              Tab(text: 'المتاحة', icon: Icon(Icons.inbox)),
              Tab(text: 'طلباتي', icon: Icon(Icons.assignment)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAvailableOrdersTab(),
            _buildMyOrdersTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableOrdersTab() {
    return Obx(() {
      if (!controller.isOnline.value) {
        return const EmptyState(
          icon: Icons.wifi_off,
          title: 'أنت غير متصل',
          subtitle: 'يرجى الاتصال لرؤية الطلبات المتاحة',
        );
      }

      if (controller.availableOrders.isEmpty) {
        return const EmptyState(
          icon: Icons.inbox_rounded,
          title: 'لا توجد طلبات متاحة',
          subtitle: 'ستظهر الطلبات الجديدة هنا',
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadAvailableOrders,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.availableOrders.length,
          itemBuilder: (context, index) {
            final order = controller.availableOrders[index];
            return _buildOrderCard(order, isAvailable: true);
          },
        ),
      );
    });
  }

  Widget _buildMyOrdersTab() {
    return Obx(() {
      if (controller.myOrders.isEmpty) {
        return const EmptyState(
          icon: Icons.assignment_outlined,
          title: 'لا توجد طلبات',
          subtitle: 'ستظهر طلباتك المقبولة هنا',
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadMyOrders,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.myOrders.length,
          itemBuilder: (context, index) {
            final order = controller.myOrders[index];
            return _buildOrderCard(order, isAvailable: false);
          },
        ),
      );
    });
  }

  Widget _buildOrderCard(order, {required bool isAvailable}) {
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
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.directions_car, size: 16, color: AppColors.textMedium),
                    const SizedBox(width: 6),
                    Text(order.vehicleInfo, style: const TextStyle(fontSize: 13)),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: AppColors.textMedium),
                    const SizedBox(width: 6),
                    Text(Helpers.timeAgo(order.createdAt), style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          if (isAvailable || !order.isCompleted) ...[
            const SizedBox(height: 12),
            _buildOrderActions(order, isAvailable),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderActions(order, bool isAvailable) {
    if (isAvailable) {
      return ElevatedButton.icon(
        onPressed: () => controller.acceptOrder(order.id!),
        icon: const Icon(Icons.check_circle),
        label: const Text('قبول الطلب'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          minimumSize: const Size(double.infinity, 44),
        ),
      );
    }

    if (order.isAccepted || order.isOnTheWay) {
      return ElevatedButton.icon(
        onPressed: () => controller.startExecution(order.id!),
        icon: const Icon(Icons.play_arrow),
        label: const Text('بدء التنفيذ'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryOrange,
          foregroundColor: AppColors.white,
          minimumSize: const Size(double.infinity, 44),
        ),
      );
    }

    if (order.isInProgress) {
      return ElevatedButton.icon(
        onPressed: () => controller.completeOrder(order.id!),
        icon: const Icon(Icons.check_circle),
        label: const Text('إكمال الطلب'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: AppColors.white,
          minimumSize: const Size(double.infinity, 44),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}