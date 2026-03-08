import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'app_colors.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  // ═══════════════════════════════════════════════════════════════
  // Pick Image from Gallery
  // ═══════════════════════════════════════════════════════════════
  static Future<File?> pickFromGallery({
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: imageQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image from gallery: $e');
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Pick Image from Camera
  // ═══════════════════════════════════════════════════════════════
  static Future<File?> pickFromCamera({
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: imageQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image from camera: $e');
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Pick Multiple Images
  // ═══════════════════════════════════════════════════════════════
  static Future<List<File>> pickMultipleImages({
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
    int? limit,
  }) async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: imageQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        limit: limit,
      );
      return images.map((xFile) => File(xFile.path)).toList();
    } catch (e) {
      debugPrint('Error picking multiple images: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // Show Image Source Dialog
  // ═══════════════════════════════════════════════════════════════
  static Future<File?> showImageSourceDialog({
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
  }) async {
    return await Get.bottomSheet<File?>(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'اختر مصدر الصورة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ImageSourceOption(
                  icon: Icons.camera_alt_rounded,
                  label: 'الكاميرا',
                  color: AppColors.primaryBlue,
                  onTap: () async {
                    final file = await pickFromCamera(
                      imageQuality: imageQuality,
                      maxWidth: maxWidth,
                      maxHeight: maxHeight,
                    );
                    Get.back(result: file);
                  },
                ),
                _ImageSourceOption(
                  icon: Icons.photo_library_rounded,
                  label: 'المعرض',
                  color: AppColors.primaryGreen,
                  onTap: () async {
                    final file = await pickFromGallery(
                      imageQuality: imageQuality,
                      maxWidth: maxWidth,
                      maxHeight: maxHeight,
                    );
                    Get.back(result: file);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Get File Size
  // ═══════════════════════════════════════════════════════════════
  static String getFileSize(File file) {
    final bytes = file.lengthSync();
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _ImageSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ImageSourceOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}