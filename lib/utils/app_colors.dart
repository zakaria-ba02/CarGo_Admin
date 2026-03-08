import 'package:flutter/material.dart';

class AppColors {
  // ═══════════════════════════════════════════════════════════════
  // الألوان الأساسية - Modern & Vibrant
  // ═══════════════════════════════════════════════════════════════
  static const Color primaryBlue = Color(0xFF2563EB);      // أزرق حيوي
  static const Color primaryGreen = Color(0xFF10B981);     // أخضر زمردي
  static const Color primaryOrange = Color(0xFFFF9800);    // برتقالي دافئ
  static const Color primaryPurple = Color(0xFF8B5CF6);    // بنفسجي عصري

  // ═══════════════════════════════════════════════════════════════
  // ألوان ثانوية
  // ═══════════════════════════════════════════════════════════════
  static const Color secondaryBlue = Color(0xFF3B82F6);    // أزرق فاتح
  static const Color secondaryGreen = Color(0xFF34D399);   // أخضر فاتح
  static const Color accentColor = Color(0xFF06B6D4);      // تركواز

  // ═══════════════════════════════════════════════════════════════
  // ألوان النصوص
  // ═══════════════════════════════════════════════════════════════
  static const Color textDark = Color(0xFF1F2937);         // رمادي داكن جداً - للعناوين
  static const Color textMedium = Color(0xFF6B7280);       // رمادي متوسط - للنص العادي
  static const Color textLight = Color(0xFF9CA3AF);        // رمادي فاتح - للنص الثانوي

  // ═══════════════════════════════════════════════════════════════
  // ألوان الخلفيات
  // ═══════════════════════════════════════════════════════════════
  static const Color background = Color(0xFFF9FAFB);       // أبيض مائل للرمادي
  static const Color cardBackground = Color(0xFFFFFFFF);   // أبيض نقي
  static const Color scaffoldBackground = Color(0xFFF3F4F6); // خلفية فاتحة

  // ═══════════════════════════════════════════════════════════════
  // ألوان الحالات
  // ═══════════════════════════════════════════════════════════════
  static const Color success = Color(0xFF10B981);          // أخضر نجاح ✅
  static const Color error = Color(0xFFEF4444);            // أحمر خطأ ❌
  static const Color warning = Color(0xFFF59E0B);          // أصفر تحذير ⚠️
  static const Color info = Color(0xFF3B82F6);             // أزرق معلومات ℹ️

  // ═══════════════════════════════════════════════════════════════
  // ألوان إضافية
  // ═══════════════════════════════════════════════════════════════
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;
  static const Color divider = Color(0xFFE5E7EB);          // للفواصل
  static const Color shadow = Color(0x1A000000);           // للظلال (10%)
  static const Color shimmer = Color(0xFFE5E7EB);          // للـ Loading

  // ═══════════════════════════════════════════════════════════════
  // ألوان داكنة (للنسخة المعتمة من الحالات)
  // ═══════════════════════════════════════════════════════════════
  static const Color successDark = Color(0xFF059669);      // أخضر داكن
  static const Color errorDark = Color(0xFFDC2626);        // أحمر داكن
  static const Color warningDark = Color(0xFFB45309);      // برتقالي داكن
  static const Color infoDark = Color(0xFF1D4ED8);         // أزرق داكن

  // ═══════════════════════════════════════════════════════════════
  // التدرجات (Gradients)
  // ═══════════════════════════════════════════════════════════════

  // تدرج أزرق - للـ Headers و AppBar
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryBlue, Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // تدرج أزرق-بنفسجي - للـ Headers المميزة
  static const LinearGradient bluePurpleGradient = LinearGradient(
    colors: [primaryBlue, primaryPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // تدرج أخضر - للأزرار و النجاح
  static const LinearGradient greenGradient = LinearGradient(
    colors: [primaryGreen, Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // تدرج غروب - للعروض والتنبيهات
  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // تدرج محيط - للتصاميم المميزة
  static const LinearGradient oceanGradient = LinearGradient(
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // تدرج ذهبي - للتقييمات والجوائز
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ═══════════════════════════════════════════════════════════════
  // دوال مساعدة
  // ═══════════════════════════════════════════════════════════════

  // الحصول على لون بشفافية
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }

  // الحصول على لون الحالة
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'completed':
      case 'approved':
      case 'active':
        return success;
      case 'error':
      case 'failed':
      case 'rejected':
      case 'cancelled':
        return error;
      case 'warning':
      case 'pending':
      case 'processing':
        return warning;
      case 'info':
      default:
        return info;
    }
  }

  // الحصول على لون حالة الطلب
  static Color getOrderStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return warning;
      case 'accepted':
        return info;
      case 'on_the_way':
        return primaryPurple;
      case 'in_progress':
        return primaryOrange;
      case 'completed':
        return success;
      case 'cancelled':
      case 'failed':
        return error;
      default:
        return textMedium;
    }
  }

  // الحصول على لون حالة السائق
  static Color getDriverStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return success;
      case 'busy':
        return warning;
      case 'offline':
        return textLight;
      case 'on_break':
        return primaryOrange;
      default:
        return textMedium;
    }
  }
}