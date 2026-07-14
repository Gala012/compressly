import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../main.dart';
class CompresslyMediaTypeSheet extends StatelessWidget {
  const CompresslyMediaTypeSheet({this.pickOnly = false, super.key});
  final bool pickOnly;
  static Future<void> show() {
    return showModalBottomSheet<void>(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
      ),
      builder: (_) => const CompresslyMediaTypeSheet(),
    );
  }
  static Future<String?> pick() {
    return showModalBottomSheet<String>(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
      ),
      builder: (_) => const CompresslyMediaTypeSheet(pickOnly: true),
    );
  }
  void _onMediaTypeTap(String type) {
    if (pickOnly) {
      Get.back(result: type);
      return;
    }
    Get.back();
    Get.toNamed(
      '/compress/target-size',
      arguments: {'mediaType': type},
    );
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 36.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: borderColor,
              borderRadius: BorderRadius.circular(2.w),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 4.h),
            child: Text(
              'Select Media Type',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
          ),
          _buildMediaRow(
            Icons.image_rounded,
            primaryContainer,
            primaryColor,
            'Image',
            '≤200 KB / ≤500 KB / ≤2 MB',
            'image',
          ),
          _buildMediaRow(
            Icons.videocam_rounded,
            secondaryContainer,
            secondaryColor,
            'Video',
            '≤10 MB / ≤25 MB / ≤50 MB / ≤100 MB',
            'video',
          ),
          _buildMediaRow(
            Icons.music_note_rounded,
            const Color(0xFFF3F0FF),
            const Color(0xFF8B5CF6),
            'Audio',
            '≤5 MB / ≤10 MB / ≤20 MB / ≤50 MB',
            'audio',
            isLast: true,
          ),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }
  Widget _buildMediaRow(
    IconData icon,
    Color iconBg,
    Color iconColor,
    String title,
    String sizesText,
    String type, {
    bool isLast = false,
  }) {
    return GestureDetector(
      onTap: () => _onMediaTypeTap(type),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
        decoration: BoxDecoration(
          border: Border(
            bottom: isLast
                ? BorderSide.none
                : BorderSide(color: const Color(0xFFF0F0F0)),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12.w),
              ),
              child: Icon(icon, size: 20.w, color: iconColor),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    sizesText,
                    style: TextStyle(fontSize: 12.sp, color: textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 14.w, color: textDisabled),
          ],
        ),
      ),
    );
  }
}
