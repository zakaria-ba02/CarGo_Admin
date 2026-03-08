import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/driver_home_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/route_service.dart';
import '../widgets/custom_card.dart';

class DriverMapView extends StatefulWidget {
  const DriverMapView({super.key});

  @override
  State<DriverMapView> createState() => _DriverMapViewState();
}

class _DriverMapViewState extends State<DriverMapView> {
  final DriverHomeController controller = Get.find<DriverHomeController>();
  final MapController mapController = MapController();

  List<LatLng> routePoints = [];
  bool isLoadingRoute = false;
  double? distanceKm;
  int? estimatedMinutes;

  @override
  void initState() {
    super.initState();
    controller.getCurrentLocation();
    _loadRoute();
  }

  Future<void> _loadRoute() async {
    final position = controller.currentPosition.value;
    final order = controller.currentOrder.value;

    if (position == null || order?.location == null) return;

    setState(() => isLoadingRoute = true);

    try {
      // جلب المسار الحقيقي
      final points = await RouteService.getRoute(
        startLat: position.latitude,
        startLng: position.longitude,
        endLat: order!.location.latitude,
        endLng: order.location.longitude,
      );

      // حساب المسافة والوقت
      final distance = RouteService.calculateDistance(
        startLat: position.latitude,
        startLng: position.longitude,
        endLat: order.location.latitude,
        endLng: order.location.longitude,
      );

      setState(() {
        routePoints = points;
        distanceKm = distance;
        estimatedMinutes = RouteService.estimateTime(distanceKm: distance);
        isLoadingRoute = false;
      });
    } catch (e) {
      setState(() => isLoadingRoute = false);
      debugPrint('Error loading route: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الخريطة'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              await controller.getCurrentLocation();
              _loadRoute();
              final pos = controller.currentPosition.value;
              if (pos != null) {
                mapController.move(LatLng(pos.latitude, pos.longitude), 15);
              }
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث الموقع',
          ),
          IconButton(
            onPressed: () {
              final pos = controller.currentPosition.value;
              if (pos != null) {
                mapController.move(LatLng(pos.latitude, pos.longitude), 15);
              }
            },
            icon: const Icon(Icons.my_location),
            tooltip: 'موقعي',
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildMap(),

          // مؤشر التحميل
          if (isLoadingRoute)
            const Positioned(
              top: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('جاري تحميل المسار...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // معلومات المسافة والوقت
          if (distanceKm != null && estimatedMinutes != null)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Card(
                color: AppColors.primaryBlue,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoItem(
                        Icons.straighten,
                        '${distanceKm!.toStringAsFixed(1)} كم',
                        'المسافة',
                      ),
                      Container(width: 1, height: 40, color: Colors.white30),
                      _buildInfoItem(
                        Icons.access_time,
                        '$estimatedMinutes دقيقة',
                        'الوقت المتوقع',
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // البطاقة السفلية
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: _buildInfoCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildMap() {
    return Obx(() {
      final position = controller.currentPosition.value;
      final order = controller.currentOrder.value;

      LatLng center = const LatLng(24.7136, 46.6753);
      if (position != null) {
        center = LatLng(position.latitude, position.longitude);
      }

      List<Marker> markers = [];

      // موقع السائق
      if (position != null) {
        markers.add(
          Marker(
            point: LatLng(position.latitude, position.longitude),
            width: 50,
            height: 50,
            child: _buildDriverMarker(),
          ),
        );
      }

      // موقع الزبون
      if (order?.location != null) {
        markers.add(
          Marker(
            point: LatLng(order!.location.latitude, order.location.longitude),
            width: 50,
            height: 50,
            child: _buildDestinationMarker(),
          ),
        );
      }

      return FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 14.0,
          onMapReady: () {
            // ضبط الخريطة لتظهر كلا النقطتين
            if (position != null && order?.location != null) {
              final bounds = LatLngBounds(
                LatLng(position.latitude, position.longitude),
                LatLng(order!.location.latitude, order.location.longitude),
              );
              mapController.fitCamera(
                CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(80)),
              );
            }
          },
        ),
        children: [
          // طبقة الخريطة
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.carservices.driver',
          ),

          // المسار
          if (routePoints.isNotEmpty)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: routePoints,
                  color: AppColors.primaryBlue,
                  strokeWidth: 5,
                  borderColor: AppColors.primaryBlue.withOpacity(0.3),
                  borderStrokeWidth: 8,
                ),
              ],
            ),

          // العلامات
          MarkerLayer(markers: markers),
        ],
      );
    });
  }

  Widget _buildDriverMarker() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.4),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Center(
        child: Icon(Icons.drive_eta, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildDestinationMarker() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.error,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.error.withOpacity(0.4),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Center(
        child: Icon(Icons.location_on, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Obx(() {
      final order = controller.currentOrder.value;
      final address = controller.currentAddress.value;
      final isGpsEnabled = controller.isLocationEnabled.value;

      return CustomCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معلومات الطلب
            if (order != null) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.person_pin_circle, color: AppColors.error),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          order.serviceName,
                          style: const TextStyle(color: AppColors.textMedium),
                        ),
                        if (order.location.address.isNotEmpty)
                          Text(
                            order.location.address,
                            style: const TextStyle(color: AppColors.textLight, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // أزرار الإجراءات
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // فتح تطبيق الخرائط للتنقل
                        final lat = order.location.latitude;
                        final lng = order.location.longitude;
                        // يمكن استخدام url_launcher لفتح Google Maps
                      },
                      icon: const Icon(Icons.directions),
                      label: const Text('التنقل'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (order.isInProgress)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => controller.completeOrder(order.id!),
                        icon: const Icon(Icons.check_circle),
                        label: const Text('إكمال'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ] else ...[
              // لا يوجد طلب حالي
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'لا يوجد طلب حالي',
                    style: TextStyle(color: AppColors.textMedium),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 8),

            // حالة GPS
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isGpsEnabled ? Icons.gps_fixed : Icons.gps_off,
                    size: 14,
                    color: isGpsEnabled ? AppColors.success : AppColors.error,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isGpsEnabled ? 'GPS مُفعّل' : 'GPS غير مُفعّل',
                    style: TextStyle(
                      color: isGpsEnabled ? AppColors.success : AppColors.error,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}