import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteService {
  // استخدام OSRM API المجاني للحصول على المسار
  static const String _osrmBaseUrl = 'https://router.project-osrm.org/route/v1/driving';

  /// الحصول على نقاط المسار بين موقعين
  static Future<List<LatLng>> getRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) async {
    try {
      final url = '$_osrmBaseUrl/$startLng,$startLat;$endLng,$endLat'
          '?overview=full&geometries=geojson';

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final coordinates = data['routes'][0]['geometry']['coordinates'] as List;

          return coordinates.map<LatLng>((coord) {
            return LatLng(coord[1].toDouble(), coord[0].toDouble());
          }).toList();
        }
      }

      // إذا فشل، نرجع خط مستقيم
      return [
        LatLng(startLat, startLng),
        LatLng(endLat, endLng),
      ];
    } catch (e) {
      print('Error getting route: $e');
      // في حالة الخطأ، نرجع خط مستقيم
      return [
        LatLng(startLat, startLng),
        LatLng(endLat, endLng),
      ];
    }
  }

  /// حساب المسافة بين نقطتين (بالكيلومتر)
  static double calculateDistance({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    final distance = const Distance();
    return distance.as(
      LengthUnit.Kilometer,
      LatLng(startLat, startLng),
      LatLng(endLat, endLng),
    );
  }

  /// حساب الوقت المتوقع (بالدقائق) - تقريبي بناءً على سرعة 40 كم/ساعة
  static int estimateTime({
    required double distanceKm,
    double avgSpeedKmh = 40,
  }) {
    return ((distanceKm / avgSpeedKmh) * 60).round();
  }
}