import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/driver_home_controller.dart';
import '../../data/models/models.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';

class CompleteOrderView extends StatefulWidget {
  final OrderModel order;

  const CompleteOrderView({super.key, required this.order});

  @override
  State<CompleteOrderView> createState() => _CompleteOrderViewState();
}

class _CompleteOrderViewState extends State<CompleteOrderView> {
  final DriverHomeController controller = Get.find<DriverHomeController>();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  double get unitPrice => widget.order.service?.basePrice ?? widget.order.totalPrice;
  String get unitName => _getUnitName(widget.order.service?.serviceType ?? '');

  double totalPrice = 0;
  double quantity = 0;

  @override
  void initState() {
    super.initState();
    totalPrice = widget.order.totalPrice;
  }

  String _getUnitName(String serviceType) {
    switch (serviceType.toLowerCase()) {
      case 'fuel':
        return 'لتر';
      case 'oil':
      case 'oil_change':
        return 'لتر';
      case 'car_wash':
        return 'مرة';
      case 'battery':
        return 'قطعة';
      case 'tires':
        return 'إطار';
      default:
        return 'وحدة';
    }
  }

  void _calculateTotal() {
    final qty = double.tryParse(quantityController.text) ?? 0;
    setState(() {
      quantity = qty;
      totalPrice = qty * unitPrice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إكمال الطلب'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معلومات الطلب
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Helpers.getServiceTypeIcon(widget.order.service?.serviceType ?? 'fuel'),
                          color: AppColors.primaryBlue,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.order.serviceName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.order.customerName,
                              style: const TextStyle(color: AppColors.textMedium),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // معلومات المركبة
                  _buildInfoRow('المركبة', widget.order.vehicleInfo),
                  const SizedBox(height: 8),
                  _buildInfoRow('سعر الوحدة', '${unitPrice.toStringAsFixed(0)} ل.س / $unitName'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // إدخال الكمية
            const Text(
              'الكمية المُقدمة',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),

            CustomCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: quantityController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                          ],
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: '0',
                            hintStyle: TextStyle(color: AppColors.textLight),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onChanged: (_) => _calculateTotal(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            unitName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // أزرار سريعة للكمية
                  if (widget.order.service?.serviceType?.toLowerCase() == 'fuel')
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [5, 10, 15, 20, 25, 30, 40, 50].map((amount) {
                        return ActionChip(
                          label: Text('$amount $unitName'),
                          onPressed: () {
                            quantityController.text = amount.toString();
                            _calculateTotal();
                          },
                          backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ملاحظات
            const Text(
              'ملاحظات (اختياري)',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),

            CustomTextField(
              controller: notesController,
              label: 'أضف ملاحظات...',
              maxLines: 3,
            ),

            const SizedBox(height: 32),

            // ملخص السعر
            CustomCard(
              gradient: AppColors.primaryGradient,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'الإجمالي',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '${totalPrice.toStringAsFixed(0)} ل.س',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (quantity > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      '$quantity $unitName × ${unitPrice.toStringAsFixed(0)} ل.س',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // زر إكمال الطلب
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: quantity > 0 ? () => _completeOrder() : null,
                icon: const Icon(Icons.check_circle, size: 24),
                label: const Text(
                  'إكمال الطلب',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.textLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMedium)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Future<void> _completeOrder() async {
    if (quantity <= 0) {
      Helpers.showErrorSnackbar('الرجاء إدخال الكمية');
      return;
    }

    final confirm = await Helpers.showConfirmDialog(
      title: 'تأكيد إكمال الطلب',
      message: 'الكمية: $quantity $unitName\nالإجمالي: ${totalPrice.toStringAsFixed(0)} ل.س\n\nهل تريد إكمال الطلب؟',
      confirmText: 'إكمال',
      confirmColor: AppColors.success,
    );

    if (confirm != true) return;

    // إكمال الطلب مع الكمية والسعر
    await controller.completeOrderWithDetails(
      orderId: widget.order.id!,
      quantity: quantity,
      totalPrice: totalPrice,
      notes: notesController.text.trim(),
    );
  }

  @override
  void dispose() {
    quantityController.dispose();
    notesController.dispose();
    super.dispose();
  }
}