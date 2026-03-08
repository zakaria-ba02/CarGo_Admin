import 'package:get/get.dart';
import '../controllers/controllers.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // Auth Controller - Global
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);

    // Admin Controllers
    Get.lazyPut<AdminDashboardController>(() => AdminDashboardController(), fenix: true);
    Get.lazyPut<ServicesController>(() => ServicesController(), fenix: true);
    Get.lazyPut<InventoryController>(() => InventoryController(), fenix: true);
    Get.lazyPut<OrdersController>(() => OrdersController(), fenix: true);

    // Driver Controllers
    Get.lazyPut<DriverHomeController>(() => DriverHomeController(), fenix: true);
  }
}

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}