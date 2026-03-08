import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/services_controller.dart';
import '../../data/models/models.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';

class ServiceRatingsSheet extends StatelessWidget {
  final ServiceModel service;

  const ServiceRatingsSheet({super.key, required this.service});

  static void show(BuildContext context, ServiceModel service) {
    final controller = Get.find<ServicesController>();
    controller.loadServiceRatings(service.id!);

    Get.bottomSheet(
      ServiceRatingsSheet(service: service),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ServicesController>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Obx(() {
              if (controller.isLoadingRatings.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final ratings = controller.serviceRatings;
              final avg = controller.serviceAvgRating.value;
              final dist = controller.ratingDistribution;

              // إذا ما في تقييمات من الـ API، نعرض بيانات افتراضية
              final bool useMock = ratings.isEmpty;
              final List<_MockRating> mockRatings = useMock ? _getMockRatings() : [];
              final double displayAvg = useMock ? 4.2 : avg;
              final int totalCount = useMock ? mockRatings.length : ratings.length;
              final Map<int, int> displayDist = useMock
                  ? {5: 3, 4: 2, 3: 1, 2: 0, 1: 0}
                  : Map<int, int>.from(dist);

              return RefreshIndicator(
                onRefresh: () => controller.loadServiceRatings(service.id!),
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    if (useMock) _buildMockBanner(),
                    _buildRatingSummary(displayAvg, totalCount, displayDist),
                    const SizedBox(height: 20),
                    _buildDistributionBars(displayDist, totalCount),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),
                    Text(
                      'التقييمات ($totalCount)',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    const SizedBox(height: 12),
                    if (useMock)
                      ...mockRatings.map((r) => _buildMockRatingItem(r))
                    else
                      ...ratings.map((r) => _buildRatingItem(r, controller)),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Header
  // ═══════════════════════════════════════════════════════════════
  Widget _buildHeader() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Helpers.getServiceTypeIcon(service.serviceType),
                  color: AppColors.primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تقييمات ${service.name}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${service.orderCount} طلب',
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Mock Data Banner
  // ═══════════════════════════════════════════════════════════════
  Widget _buildMockBanner() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: Color(0xFFE65100)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'بيانات تجريبية - لا توجد تقييمات حقيقية بعد',
              style: TextStyle(
                color: Color(0xFFE65100),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Rating Summary
  // ═══════════════════════════════════════════════════════════════
  Widget _buildRatingSummary(double avg, int total, Map<int, int> dist) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryBlue.withOpacity(0.05),
            AppColors.primaryBlue.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryBlue.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          // الرقم الكبير
          Column(
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBlue,
                  height: 1,
                ),
              ),
              const SizedBox(height: 6),
              _buildStarsRow(avg, size: 18),
              const SizedBox(height: 4),
              Text(
                '$total تقييم',
                style: const TextStyle(color: AppColors.textLight, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(width: 24),
          // التوزيع المصغر
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                final star = 5 - index;
                final count = dist[star] ?? 0;
                final percentage = total > 0 ? count / total : 0.0;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        '$star',
                        style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, size: 12, color: Color(0xFFFFB800)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: percentage,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(_getBarColor(star)),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 20,
                        child: Text(
                          '$count',
                          style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Distribution Bars
  // ═══════════════════════════════════════════════════════════════
  Widget _buildDistributionBars(Map<int, int> dist, int total) {
    if (total == 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'توزيع التقييمات',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        const SizedBox(height: 12),
        ...List.generate(5, (index) {
          final star = 5 - index;
          final count = dist[star] ?? 0;
          final percentage = total > 0 ? count / total : 0.0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Row(
                    children: List.generate(
                      star,
                          (_) => const Icon(Icons.star, size: 12, color: Color(0xFFFFB800)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: percentage,
                      backgroundColor: Colors.grey[100],
                      valueColor: AlwaysStoppedAnimation<Color>(_getBarColor(star)),
                      minHeight: 10,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 50,
                  child: Text(
                    '${(percentage * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMedium,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Real Rating Item
  // ═══════════════════════════════════════════════════════════════
  Widget _buildRatingItem(RatingModel rating, ServicesController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                child: Text(
                  rating.displayName.isNotEmpty
                      ? rating.displayName[0].toUpperCase()
                      : '؟',
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rating.displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    if (rating.createdAt != null)
                      Text(
                        Helpers.formatDate(rating.createdAt!),
                        style: const TextStyle(color: AppColors.textLight, fontSize: 11),
                      ),
                  ],
                ),
              ),
              _buildStarsRow(rating.rating, size: 14),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, size: 18, color: Colors.grey[400]),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('حذف التقييم', style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'delete' && rating.id != null) {
                    controller.deleteRating(rating.id!, service.id!);
                  }
                },
              ),
            ],
          ),
          if (rating.comment != null && rating.comment!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              rating.comment!,
              style: const TextStyle(fontSize: 13, color: AppColors.textDark, height: 1.5),
            ),
          ],
          if (rating.photos != null && rating.photos!.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 70,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: rating.photos!.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      rating.photos![index],
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 70,
                        height: 70,
                        color: Colors.grey[200],
                        child: const Icon(Icons.broken_image, size: 24),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Mock Rating Item
  // ═══════════════════════════════════════════════════════════════
  Widget _buildMockRatingItem(_MockRating rating) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: _getAvatarColor(rating.name),
                child: Text(
                  rating.name[0],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rating.name,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    Text(
                      rating.date,
                      style: const TextStyle(color: AppColors.textLight, fontSize: 11),
                    ),
                  ],
                ),
              ),
              _buildStarsRow(rating.stars, size: 14),
            ],
          ),
          if (rating.comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              rating.comment,
              style: const TextStyle(fontSize: 13, color: AppColors.textDark, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Helpers
  // ═══════════════════════════════════════════════════════════════
  Widget _buildStarsRow(double rating, {double size = 16}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, size: size, color: const Color(0xFFFFB800));
        } else if (index < rating.ceil() && rating % 1 != 0) {
          return Icon(Icons.star_half, size: size, color: const Color(0xFFFFB800));
        } else {
          return Icon(Icons.star_border, size: size, color: Colors.grey[300]);
        }
      }),
    );
  }

  Color _getBarColor(int star) {
    switch (star) {
      case 5: return const Color(0xFF4CAF50);
      case 4: return const Color(0xFF8BC34A);
      case 3: return const Color(0xFFFFB800);
      case 2: return const Color(0xFFFF9800);
      case 1: return const Color(0xFFF44336);
      default: return Colors.grey;
    }
  }

  Color _getAvatarColor(String name) {
    final colors = [
      const Color(0xFF1976D2),
      const Color(0xFF388E3C),
      const Color(0xFFE64A19),
      const Color(0xFF7B1FA2),
      const Color(0xFF00796B),
      const Color(0xFFC2185B),
    ];
    return colors[name.hashCode % colors.length];
  }

  // ═══════════════════════════════════════════════════════════════
  // Mock Data
  // ═══════════════════════════════════════════════════════════════
  List<_MockRating> _getMockRatings() {
    return [
      _MockRating(
        name: 'أحمد محمد',
        stars: 5,
        comment: 'خدمة ممتازة وسريعة، شكراً لكم!',
        date: 'منذ يوم',
      ),
      _MockRating(
        name: 'سارة العلي',
        stars: 5,
        comment: 'تجربة رائعة، السائق كان محترف جداً',
        date: 'منذ 3 أيام',
      ),
      _MockRating(
        name: 'خالد السعيد',
        stars: 4,
        comment: 'خدمة جيدة بشكل عام، وصلوا في الوقت المحدد',
        date: 'منذ أسبوع',
      ),
      _MockRating(
        name: 'فاطمة الحربي',
        stars: 4,
        comment: 'جيدة لكن الأسعار مرتفعة قليلاً',
        date: 'منذ أسبوعين',
      ),
      _MockRating(
        name: 'عبدالله العمري',
        stars: 5,
        comment: '',
        date: 'منذ 3 أسابيع',
      ),
      _MockRating(
        name: 'نورة الشمري',
        stars: 3,
        comment: 'الخدمة جيدة لكن تأخروا شوي',
        date: 'منذ شهر',
      ),
    ];
  }
}

// ═══════════════════════════════════════════════════════════════
// Mock Rating Model
// ═══════════════════════════════════════════════════════════════
class _MockRating {
  final String name;
  final double stars;
  final String comment;
  final String date;

  _MockRating({
    required this.name,
    required this.stars,
    required this.comment,
    required this.date,
  });
}