import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';


class StatusBadge extends StatelessWidget {
  final String status;
  final bool isOrderStatus;
  final bool isDriverStatus;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.isOrderStatus = true,
    this.isDriverStatus = false,
    this.fontSize,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDriverStatus
        ? AppColors.getDriverStatusColor(status)
        : AppColors.getOrderStatusColor(status);

    final text = isDriverStatus
        ? Helpers.getDriverStatusText(status)
        : Helpers.getOrderStatusText(status);

    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: fontSize ?? 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class ServiceTypeBadge extends StatelessWidget {
  final String type;
  final double? fontSize;

  const ServiceTypeBadge({
    super.key,
    required this.type,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getTypeColor(type);
    final icon = Helpers.getServiceTypeIcon(type);
    final text = Helpers.getServiceTypeText(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: fontSize ?? 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fuel':
        return AppColors.primaryOrange;
      case 'car_wash':
        return AppColors.primaryBlue;
      case 'oil_change':
        return AppColors.primaryPurple;
      case 'battery':
        return AppColors.primaryGreen;
      case 'tires':
        return AppColors.textDark;
      default:
        return AppColors.textMedium;
    }
  }
}

class ItemTypeBadge extends StatelessWidget {
  final String type;
  final double? fontSize;

  const ItemTypeBadge({
    super.key,
    required this.type,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getTypeColor(type);
    final text = Helpers.getItemTypeText(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: fontSize ?? 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fuel':
        return AppColors.primaryOrange;
      case 'oil':
        return AppColors.primaryPurple;
      case 'battery':
        return AppColors.primaryGreen;
      case 'tires':
        return AppColors.textDark;
      default:
        return AppColors.textMedium;
    }
  }
}

class LowStockBadge extends StatelessWidget {
  const LowStockBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, size: 12, color: AppColors.error),
          SizedBox(width: 4),
          Text(
            'مخزون منخفض',
            style: TextStyle(
              color: AppColors.error,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}