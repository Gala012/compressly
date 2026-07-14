import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/compressly_compare_slider.dart';
import '../../main.dart';
import 'compressly_image_compress_logic.dart';
class CompresslyImageCompressView
    extends GetView<CompresslyImageCompressLogic> {
  const CompresslyImageCompressView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildAppBar(),
          if (controller.showModeSwitcher) _buildModeSwitcher(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
              child: Column(
                children: [
                  if (!controller.showModeSwitcher) ...[
                    _buildModeHeader(),
                    SizedBox(height: 12.h),
                  ],
                  _buildScenarioBanner(),
                  SizedBox(height: 12.h),
                  _buildQuickTargetChips(),
                  SizedBox(height: 12.h),
                  _buildComparePreview(),
                  SizedBox(height: 16.h),
                  _buildCompressionSettings(),
                  _buildTransparencyWarning(),
                  SizedBox(height: 16.h),
                  _buildAnalysisCard(),
                  if (controller.showModeSwitcher) ...[
                    SizedBox(height: 16.h),
                    _buildModeNotice(),
                  ],
                ],
              ),
            ),
          ),
          _buildStartButton(),
        ],
      ),
    );
  }
  Widget _buildAppBar() {
    return Container(
      color: surfaceColor,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
          child: Row(
            children: [
              GestureDetector(
                onTap: controller.onBackTap,
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(18.w),
                  ),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 22.w,
                    color: textPrimary,
                  ),
                ),
              ),
              Expanded(
                child: Obx(
                  () => Text(
                    controller.pageTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 36.w),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildModeHeader() {
    return Obx(() {
      final isSmart = controller.isSmartMode;
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSmart
                ? const [Color(0xFFEF4444), Color(0xFFDC2626)]
                : const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20.w),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.pageTitle,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    controller.modeSubtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16.w),
              ),
              child: Icon(
                isSmart ? Icons.bolt_rounded : Icons.compress_rounded,
                size: 24.w,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildScenarioBanner() {
    return Obx(() {
      if (controller.scenarioTitle.value.isEmpty)
        return const SizedBox.shrink();
      final accent = controller.isSmartMode ? primaryColor : secondaryColor;
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(14.w),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 18.w, color: accent),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recommended: ${controller.scenarioTitle.value}',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    controller.scenarioReason.value,
                    style: TextStyle(fontSize: 12.sp, color: textSecondary),
                  ),
                  if (controller.showRecommendationAction) ...[
                    SizedBox(height: 8.h),
                    GestureDetector(
                      onTap: controller.onApplyRecommendation,
                      child: Text(
                        controller.recommendedMode.value == 1
                            ? 'Switch to Max'
                            : 'Switch to Smart',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildQuickTargetChips() {
    return Obx(() {
      final active = controller.quickTargetKb.value;
      return Row(
        children: [
          _buildTargetChip('No Target', 0, active == 0),
          SizedBox(width: 8.w),
          _buildTargetChip('≤2MB Limit', 2048, active == 2048),
        ],
      );
    });
  }
  Widget _buildTargetChip(String label, int kb, bool isActive) {
    final accent = controller.isSmartMode ? primaryColor : secondaryColor;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.onQuickTargetTap(kb),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isActive ? accent.withOpacity(0.12) : surfaceColor,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: isActive ? accent : borderColor),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: isActive ? accent : textSecondary,
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildComparePreview() {
    return Obx(() {
      final aspect =
          controller.imageWidth.value > 0 && controller.imageHeight.value > 0
          ? controller.imageWidth.value / controller.imageHeight.value
          : null;
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final previewHeight = aspect != null && aspect > 0
              ? width / aspect
              : 260.h;
          return GestureDetector(
            onTap: controller.onRePickImage,
            child: SizedBox(
              height: previewHeight,
              width: width,
              child: Stack(
                children: [
                  CompresslyCompareSlider(
                    originalPath: controller.imagePath.value,
                    previewPath: controller.previewAvailable.value
                        ? controller.previewPath.value
                        : '',
                    position: controller.comparePosition.value,
                    onPositionChanged: controller.onComparePositionChanged,
                    enabled:
                        !controller.isEstimating.value &&
                        controller.previewAvailable.value,
                    aspectRatio: aspect,
                  ),
                  Positioned(
                    top: 12.h,
                    right: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(8.w),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.swap_horiz_rounded,
                            size: 12.w,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Tap to change',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12.h,
                    left: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(8.w),
                      ),
                      child: Text(
                        'Original: ${controller.originalSizeLabel}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (controller.isEstimating.value)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(16.w),
                        ),
                        child: Center(
                          child: SizedBox(
                            width: 24.w,
                            height: 24.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
  Widget _buildCompressionSettings() {
    return Obx(() {
      final accent = controller.isSmartMode ? primaryColor : secondaryColor;
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(18.w),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compression Settings',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            if (controller.isSmartMode) ...[
              SizedBox(height: 12.h),
              Text(
                'Quality',
                style: TextStyle(fontSize: 12.sp, color: textSecondary),
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  _buildQualityBtn(0, 'High', accent),
                  SizedBox(width: 8.w),
                  _buildQualityBtn(1, 'Balanced', accent),
                  SizedBox(width: 8.w),
                  _buildQualityBtn(2, 'Small', accent),
                ],
              ),
            ],
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Remove EXIF',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Removes GPS & device info',
                        style: TextStyle(fontSize: 11.sp, color: textSecondary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: controller.removeExif.value,
                  onChanged: controller.onRemoveExifChanged,
                  activeThumbColor: accent,
                  activeTrackColor: accent.withOpacity(0.35),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
  Widget _buildQualityBtn(int index, String label, Color accent) {
    final isActive = controller.selectedQualityLevel.value == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.onQualityLevelTap(index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isActive ? accent.withOpacity(0.12) : bgColor,
            borderRadius: BorderRadius.circular(10.w),
            border: Border.all(color: isActive ? accent : borderColor),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: isActive ? accent : textSecondary,
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildTransparencyWarning() {
    return Obx(() {
      if (!controller.showTransparencyWarning.value) {
        return const SizedBox.shrink();
      }
      final isMax = !controller.isSmartMode;
      final bg = isMax ? const Color(0xFFFFF7ED) : const Color(0xFFEFF6FF);
      final color = isMax ? const Color(0xFFEA580C) : secondaryColor;
      final message = isMax
          ? 'Transparency detected. Max Compress may affect transparency.'
          : 'Transparency detected. Smart Compress keeps PNG format.';
      return Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12.w),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.layers_clear_rounded, size: 16.w, color: color),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(fontSize: 12.sp, color: color, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
  Widget _buildModeSwitcher() {
    return Container(
      color: surfaceColor,
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
      child: Obx(
        () => Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: const Color(0xFFEFEFF4),
            borderRadius: BorderRadius.circular(10.w),
          ),
          child: Row(
            children: [
              _buildSegBtn(0, '⚡ Smart Compress'),
              _buildSegBtn(1, '🔥 Max HEIC'),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildSegBtn(int index, String label) {
    final isActive = controller.selectedMode.value == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.onModeTap(index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isActive ? surfaceColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8.w),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: isActive ? textPrimary : textSecondary,
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildAnalysisCard() {
    return Obx(() {
      final accent = controller.isSmartMode ? primaryColor : secondaryColor;
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(18.w),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart_rounded, size: 16.w, color: accent),
                SizedBox(width: 6.w),
                Text(
                  'Image Analysis',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _buildParamCell(
                    'Resolution',
                    controller.resolutionLabel,
                  ),
                ),
                Expanded(
                  child: _buildParamCell(
                    'Format',
                    controller.imageFormat.value.isEmpty
                        ? '-'
                        : controller.imageFormat.value,
                  ),
                ),
                Expanded(
                  child: _buildParamCell(
                    'Original Size',
                    controller.originalSizeLabel,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
  Widget _buildParamCell(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.sp, color: textSecondary),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  Widget _buildModeNotice() {
    return Obx(() {
      final isSmart = controller.isSmartMode;
      final accent = isSmart ? primaryColor : secondaryColor;
      final container = isSmart ? primaryContainer : secondaryContainer;
      return Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: container,
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 16.w, color: accent),
            SizedBox(width: 10.w),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 12.sp, color: accent, height: 1.5),
                  children: [
                    TextSpan(
                      text: isSmart ? 'Smart Compress: ' : 'Max HEIC: ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: isSmart
                          ? 'Keeps original format, balances quality and file size. Recommended for most use cases.'
                          : 'Converts to HEIC format for the smallest file size. Best for iOS sharing.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildStartButton() {
    return Obx(() {
      final accent = controller.isSmartMode ? primaryColor : secondaryColor;
      final disabled =
          controller.isProcessing.value ||
          (!controller.isSmartMode && controller.isAlreadyHeic);
      return Container(
        color: bgColor,
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        child: GestureDetector(
          onTap: disabled ? null : controller.onStartCompress,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: disabled
                  ? accent.withOpacity(0.35)
                  : controller.isProcessing.value
                  ? accent.withOpacity(0.6)
                  : accent,
              borderRadius: BorderRadius.circular(16.w),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (controller.isProcessing.value)
                  SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                else
                  Icon(
                    controller.isSmartMode
                        ? Icons.bolt_rounded
                        : Icons.compress_rounded,
                    size: 20.w,
                    color: Colors.white,
                  ),
                SizedBox(width: 8.w),
                Text(
                  controller.isProcessing.value
                      ? 'Compressing...'
                      : controller.quickTargetKb.value > 0
                      ? 'Compress to ≤2MB'
                      : 'Start Compress',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
