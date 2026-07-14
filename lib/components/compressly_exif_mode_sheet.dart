import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../main.dart';
import '../utils/user_preferences.dart';
class CompresslyExifModeSheet extends StatelessWidget {
  const CompresslyExifModeSheet({
    this.pickOnly = false,
    this.initialMode,
    this.recommendedMode,
    super.key,
  });
  final bool pickOnly;
  final String? initialMode;
  final String? recommendedMode;
  static Future<void> show() async {
    final lastMode = await UserPreferences.instance.getLastExifMode();
    return showModalBottomSheet<void>(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CompresslyExifModeSheet(initialMode: lastMode),
    );
  }
  static Future<String?> pick({
    String? initialMode,
    String? recommendedMode,
  }) {
    return showModalBottomSheet<String>(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CompresslyExifModeSheet(
        pickOnly: true,
        initialMode: initialMode,
        recommendedMode: recommendedMode,
      ),
    );
  }
  Future<void> _onModeTap(String mode) async {
    await UserPreferences.instance.setLastExifMode(mode);
    if (pickOnly) {
      Get.back(result: mode);
      return;
    }
    Get.back();
    Get.toNamed(
      '/tools/exif-result',
      arguments: {'mode': mode},
    );
  }
  String? _badgeFor(String mode) {
    if (recommendedMode == mode) return 'Recommended';
    if (initialMode == mode && recommendedMode != mode) return 'Last used';
    return null;
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.97),
                borderRadius: BorderRadius.circular(16.w),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    child: Column(
                      children: [
                        Text(
                          'EXIF Privacy Options',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: textSecondary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Select what to remove',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: const Color(0xFFF0F0F0)),
                  _buildActionRow(
                    Icons.location_on_rounded,
                    const Color(0xFFEFF6FF),
                    secondaryColor,
                    'Remove GPS Location',
                    'Delete all GPS fields',
                    'gps',
                  ),
                  _buildActionRow(
                    Icons.phone_android_rounded,
                    const Color(0xFFF3F0FF),
                    const Color(0xFF8B5CF6),
                    'Remove Device Info',
                    'Brand, model, lens, serial number',
                    'device',
                  ),
                  _buildActionRow(
                    Icons.access_time_rounded,
                    const Color(0xFFECFDF5),
                    const Color(0xFF22C55E),
                    'Keep Time / Remove Others',
                    'Keep shot time, remove everything else',
                    'keep_time',
                  ),
                  _buildActionRow(
                    Icons.delete_outline_rounded,
                    primaryContainer,
                    primaryColor,
                    'Remove All EXIF Data',
                    '⚠ Irreversible, clears all metadata',
                    'all',
                    isDanger: true,
                    isLast: true,
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: Get.back,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.97),
                  borderRadius: BorderRadius.circular(16.w),
                ),
                child: Text(
                  'Cancel',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
  Widget _buildActionRow(
    IconData icon,
    Color iconBg,
    Color iconColor,
    String title,
    String subtitle,
    String mode, {
    bool isDanger = false,
    bool isLast = false,
  }) {
    final badge = _badgeFor(mode);
    final isHighlighted = badge != null;
    return GestureDetector(
      onTap: () => _onModeTap(mode),
      child: Column(
        children: [
          Container(
            color: isHighlighted
                ? primaryContainer.withOpacity(0.35)
                : Colors.transparent,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12.w),
                    ),
                    child: Icon(icon, size: 18.w, color: iconColor),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: isDanger
                                      ? const Color(0xFFFF3B30)
                                      : textPrimary,
                                ),
                              ),
                            ),
                            if (badge != null) ...[
                              SizedBox(width: 6.w),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 2.h,
                                ),
                                decoration: BoxDecoration(
                                  color: badge == 'Recommended'
                                      ? const Color(0xFFDCFCE7)
                                      : secondaryContainer,
                                  borderRadius: BorderRadius.circular(6.w),
                                ),
                                child: Text(
                                  badge,
                                  style: TextStyle(
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w700,
                                    color: badge == 'Recommended'
                                        ? const Color(0xFF16A34A)
                                        : secondaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: isDanger
                                ? const Color(0xFFFF9500)
                                : textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!isLast)
            Divider(height: 1, color: const Color(0xFFF0F0F0)),
        ],
      ),
    );
  }
}
