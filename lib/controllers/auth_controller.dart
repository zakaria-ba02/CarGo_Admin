import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/repositories/repositories.dart';
import '../data/models/models.dart';
import '../utils/storage_service.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();

  // Observable Variables
  final Rx<UserData?> currentUser = Rx<UserData?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;
  final RxString userRole = ''.obs;

  // Text Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Form Keys
  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  // ═══════════════════════════════════════════════════════════════
  // Check Auth Status
  // ═══════════════════════════════════════════════════════════════
  void checkAuthStatus() {
    final token = StorageService.getToken();
    final user = StorageService.getUser();

    if (token != null && token.isNotEmpty && user != null) {
      isLoggedIn.value = true;
      userRole.value = user['role'] ?? '';
      currentUser.value = UserData.fromJson(user);
    } else {
      isLoggedIn.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Login
  // ═══════════════════════════════════════════════════════════════
  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;

    isLoading.value = true;

    final response = await _authRepository.login(
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    isLoading.value = false;

    if (response.success && response.data != null) {
      final authData = response.data!;

      // التحقق من الدور
      final role = authData.user.role;
      if (role != AppConstants.roleAdmin && role != AppConstants.roleDriver) {
        Helpers.showErrorSnackbar('هذا التطبيق مخصص للمشرفين والسائقين فقط');
        return;
      }

      // حفظ البيانات
      await StorageService.saveToken(authData.accessToken);
      await StorageService.saveRefreshToken(authData.refreshToken);
      await StorageService.saveUser(authData.user.toJson());
      await StorageService.setLoggedIn(true);

      currentUser.value = authData.user;
      userRole.value = role;
      isLoggedIn.value = true;

      // مسح الحقول
      clearLoginFields();

      Helpers.showSuccessSnackbar(authData.message);

      // التوجيه حسب الدور
      if (role == AppConstants.roleAdmin) {
        Get.offAllNamed(AppRoutes.adminHome);
      } else {
        Get.offAllNamed(AppRoutes.driverHome);
      }
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل تسجيل الدخول');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Register (للسائقين فقط)
  // ═══════════════════════════════════════════════════════════════
  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      Helpers.showErrorSnackbar('كلمات المرور غير متطابقة');
      return;
    }

    isLoading.value = true;

    final response = await _authRepository.register(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      password: passwordController.text,
      confirmPassword: confirmPasswordController.text,
      role: AppConstants.roleCustomer, // يبدأ كعميل ثم يطلب أن يصبح سائق
    );

    isLoading.value = false;

    if (response.success && response.data != null) {
      clearRegisterFields();
      Helpers.showSuccessSnackbar('تم التسجيل بنجاح، يرجى تسجيل الدخول');
      Get.offAllNamed(AppRoutes.login);
    } else {
      Helpers.showErrorSnackbar(response.message ?? 'فشل التسجيل');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Logout
  // ═══════════════════════════════════════════════════════════════
  Future<void> logout() async {
    final confirm = await Helpers.showConfirmDialog(
      title: 'تسجيل الخروج',
      message: 'هل أنت متأكد من تسجيل الخروج؟',
      confirmText: 'خروج',
      confirmColor: Colors.red,
    );

    if (confirm != true) return;

    isLoading.value = true;

    await _authRepository.logout();
    await StorageService.logout();

    currentUser.value = null;
    userRole.value = '';
    isLoggedIn.value = false;

    isLoading.value = false;

    Get.offAllNamed(AppRoutes.login);
  }

  // ═══════════════════════════════════════════════════════════════
  // Helper Methods
  // ═══════════════════════════════════════════════════════════════
  void clearLoginFields() {
    emailController.clear();
    passwordController.clear();
  }

  void clearRegisterFields() {
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
  }

  bool get isAdmin => userRole.value == AppConstants.roleAdmin;
  bool get isDriver => userRole.value == AppConstants.roleDriver;
  String get userId => currentUser.value?.id ?? StorageService.getUserId() ?? '';
  String get userName => currentUser.value?.name ?? StorageService.getUserName() ?? '';
}