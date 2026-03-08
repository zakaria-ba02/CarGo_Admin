import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'constants.dart';

class StorageService {
  static final GetStorage _box = GetStorage();

  // ═══════════════════════════════════════════════════════════════
  // Initialize
  // ═══════════════════════════════════════════════════════════════
  static Future<void> init() async {
    await GetStorage.init();
  }

  // ═══════════════════════════════════════════════════════════════
  // Token Management
  // ═══════════════════════════════════════════════════════════════
  static Future<void> saveToken(String token) async {
    await _box.write(AppConstants.tokenKey, token);
  }

  static String? getToken() {
    return _box.read<String>(AppConstants.tokenKey);
  }

  static Future<void> saveRefreshToken(String token) async {
    await _box.write(AppConstants.refreshTokenKey, token);
  }

  static String? getRefreshToken() {
    return _box.read<String>(AppConstants.refreshTokenKey);
  }

  static Future<void> removeTokens() async {
    await _box.remove(AppConstants.tokenKey);
    await _box.remove(AppConstants.refreshTokenKey);
  }

  // ═══════════════════════════════════════════════════════════════
  // User Management
  // ═══════════════════════════════════════════════════════════════
  static Future<void> saveUser(Map<String, dynamic> user) async {
    await _box.write(AppConstants.userKey, jsonEncode(user));
  }

  static Map<String, dynamic>? getUser() {
    final userStr = _box.read<String>(AppConstants.userKey);
    if (userStr != null) {
      return jsonDecode(userStr) as Map<String, dynamic>;
    }
    return null;
  }

  static Future<void> removeUser() async {
    await _box.remove(AppConstants.userKey);
  }

  static String? getUserId() {
    final user = getUser();
    return user?['id']?.toString();
  }

  static String? getUserRole() {
    final user = getUser();
    return user?['role']?.toString();
  }

  static String? getUserName() {
    final user = getUser();
    return user?['name']?.toString();
  }

  static String? getUserEmail() {
    final user = getUser();
    return user?['email']?.toString();
  }

  // ═══════════════════════════════════════════════════════════════
  // Auth State
  // ═══════════════════════════════════════════════════════════════
  static Future<void> setLoggedIn(bool value) async {
    await _box.write(AppConstants.isLoggedInKey, value);
  }

  static bool isLoggedIn() {
    return _box.read<bool>(AppConstants.isLoggedInKey) ?? false;
  }

  static bool isAdmin() {
    return getUserRole() == AppConstants.roleAdmin;
  }

  static bool isDriver() {
    return getUserRole() == AppConstants.roleDriver;
  }

  // ═══════════════════════════════════════════════════════════════
  // Settings
  // ═══════════════════════════════════════════════════════════════
  static Future<void> saveLanguage(String lang) async {
    await _box.write(AppConstants.languageKey, lang);
  }

  static String getLanguage() {
    return _box.read<String>(AppConstants.languageKey) ?? 'ar';
  }

  static Future<void> saveTheme(String theme) async {
    await _box.write(AppConstants.themeKey, theme);
  }

  static String getTheme() {
    return _box.read<String>(AppConstants.themeKey) ?? 'light';
  }

  // ═══════════════════════════════════════════════════════════════
  // Generic Methods
  // ═══════════════════════════════════════════════════════════════
  static Future<void> write(String key, dynamic value) async {
    await _box.write(key, value);
  }

  static T? read<T>(String key) {
    return _box.read<T>(key);
  }

  static Future<void> remove(String key) async {
    await _box.remove(key);
  }

  static bool hasKey(String key) {
    return _box.hasData(key);
  }

  // ═══════════════════════════════════════════════════════════════
  // Clear All
  // ═══════════════════════════════════════════════════════════════
  static Future<void> clearAll() async {
    await _box.erase();
  }

  static Future<void> logout() async {
    await removeTokens();
    await removeUser();
    await setLoggedIn(false);
  }
}