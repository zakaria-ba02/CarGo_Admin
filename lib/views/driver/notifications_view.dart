import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/driver_home_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../widgets/custom_card.dart';
import '../widgets/empty_state.dart';

class NotificationsView extends GetView<DriverHomeController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          Obx(() {
            if (controller.notifications.any((n) => !n.isRead)) {
              return TextButton(
                onPressed: controller.markAllAsRead,
                child: const Text('قراءة الكل'),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: Obx(() {
        if (controller.notifications.isEmpty) {
          return const EmptyState(
            icon: Icons.notifications_off_outlined,
            title: 'لا توجد إشعارات',
            subtitle: 'ستظهر الإشعارات الجديدة هنا',
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadNotifications,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.notifications.length,
            itemBuilder: (context, index) {
              final notification = controller.notifications[index];
              return _buildNotificationCard(notification);
            },
          ),
        );
      }),
    );
  }

  Widget _buildNotificationCard(notification) {
    final isUnread = !notification.isRead;

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      border: isUnread ? Border.all(color: AppColors.primaryBlue.withOpacity(0.5)) : null,
      onTap: () {
        if (isUnread) {
          controller.markNotificationAsRead(notification.id!);
        }
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getNotificationColor(notification.type).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getNotificationIcon(notification.type),
              color: _getNotificationColor(notification.type),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: const TextStyle(color: AppColors.textMedium, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  Helpers.timeAgo(notification.createdAt),
                  style: const TextStyle(color: AppColors.textLight, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'order_update': return Icons.shopping_bag;
      case 'driver_assigned': return Icons.person_add;
      case 'order_completed': return Icons.check_circle;
      case 'payment': return Icons.payment;
      default: return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'order_update': return AppColors.primaryBlue;
      case 'driver_assigned': return AppColors.primaryPurple;
      case 'order_completed': return AppColors.success;
      case 'payment': return AppColors.primaryGreen;
      default: return AppColors.textMedium;
    }
  }
}