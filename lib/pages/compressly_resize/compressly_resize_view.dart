import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/text_field.dart';
import '../../main.dart';
import 'compressly_resize_logic.dart';
class CompresslyResizeView extends GetView<CompresslyResizeLogic> {
  const CompresslyResizeView({super.key});
  static const _maxPixel = 8192;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildAppBar(),
          if (controller.hasImage) _buildImageInfoBar(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!controller.hasImage) {
                return _buildEmptyPickState();
              }
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                child: GetBuilder<CompresslyResizeLogic>(
                  builder: (_) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (controller.showRecommendationCard) ...[
                        _buildSmartRecommendation(),
                        SizedBox(height: 12.h),
                      ],
                      _buildPreview(),
                      SizedBox(height: 12.h),
                      _buildCustomSizePanel(),
                      SizedBox(height: 12.h),
                      _buildPresets(),
                      SizedBox(height: 12.h),
                      _buildFitModeSelector(),
                      SizedBox(height: 12.h),
                      _buildOutputEstimate(),
                    ],
                  ),
                ),
              );
            }),
          ),
          _buildProcessButton(),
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
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Get.back(),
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
                child: Column(
                  children: [
                    Text(
                      'Resize',
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      'Custom & Preset Sizes',
                      style: TextStyle(fontSize: 11.sp, color: textSecondary),
                    ),
                  ],
                ),
              ),
              GetBuilder<CompresslyResizeLogic>(
                builder: (_) => GestureDetector(
                  onTap: controller.onPickImage,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: primaryContainer,
                      borderRadius: BorderRadius.circular(20.w),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          controller.hasImage
                              ? Icons.swap_horiz_rounded
                              : Icons.add_rounded,
                          size: 13.w,
                          color: primaryColor,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          controller.hasImage ? 'Change' : 'Select',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildEmptyPickState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: GestureDetector(
          onTap: controller.onPickImage,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 24.w),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(20.w),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    color: primaryContainer,
                    borderRadius: BorderRadius.circular(36.w),
                  ),
                  child: Icon(
                    Icons.add_photo_alternate_rounded,
                    size: 36.w,
                    color: primaryColor,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Select an Image',
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Tap to choose from your gallery.\nSupported: JPEG, PNG, HEIC, WebP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildImageInfoBar() {
    return Container(
      color: surfaceColor,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
      child: GetBuilder<CompresslyResizeLogic>(
        builder: (_) => Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12.w),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_rounded, size: 13.w, color: textSecondary),
              SizedBox(width: 6.w),
              Text(
                'Original: ${controller.originalDimensionLabel} · ${controller.originalSizeLabel}',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildSmartRecommendation() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14.w),
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 16.w,
                color: const Color(0xFF16A34A),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  'Suggested: ${controller.recommendedTitle.value}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF15803D),
                  ),
                ),
              ),
              GestureDetector(
                onTap: controller.onDismissRecommendation,
                child: Icon(
                  Icons.close_rounded,
                  size: 18.w,
                  color: const Color(0xFF16A34A),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            controller.recommendedReason.value,
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xFF166534),
              height: 1.35,
            ),
          ),
          SizedBox(height: 10.h),
          GestureDetector(
            onTap: controller.onApplyRecommendation,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFF16A34A),
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_rounded, size: 16.w, color: Colors.white),
                  SizedBox(width: 6.w),
                  Text(
                    'Apply Suggestion',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildFitModeSelector() {
    final modes = [
      (ResizeFitMode.stretch, Icons.open_in_full_rounded, 'Stretch'),
      (ResizeFitMode.crop, Icons.crop_rounded, 'Crop'),
      (ResizeFitMode.fit, Icons.fit_screen_rounded, 'Fit'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RESIZE MODE',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 8.h),
        Obx(() {
          final canApply = controller.aspectRatioDiffers;
          return Row(
            children: [
              for (var i = 0; i < modes.length; i++) ...[
                if (i > 0) SizedBox(width: 8.w),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: canApply
                        ? () => controller.onFitModeChanged(modes[i].$1)
                        : null,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: controller.fitMode.value == modes[i].$1
                            ? primaryContainer
                            : surfaceColor,
                        borderRadius: BorderRadius.circular(10.w),
                        border: Border.all(
                          color: controller.fitMode.value == modes[i].$1
                              ? primaryColor
                              : borderColor,
                          width: 1.5,
                        ),
                      ),
                      child: Opacity(
                        opacity: canApply ? 1 : 0.55,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              modes[i].$2,
                              size: 16.w,
                              color: controller.fitMode.value == modes[i].$1
                                  ? primaryColor
                                  : textSecondary,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              modes[i].$3,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: controller.fitMode.value == modes[i].$1
                                    ? primaryColor
                                    : textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        }),
        Obx(() {
          if (!controller.aspectRatioDiffers) {
            return Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Text(
                'Output matches original aspect ratio. Pick a preset, unlock width/height, or use Swap to change aspect ratio first.',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: textSecondary,
                  height: 1.3,
                ),
              ),
            );
          }
          return Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Text(
              _fitModeHint(controller.fitMode.value),
              style: TextStyle(
                fontSize: 11.sp,
                color: textSecondary,
                height: 1.3,
              ),
            ),
          );
        }),
      ],
    );
  }
  String _fitModeHint(ResizeFitMode mode) {
    switch (mode) {
      case ResizeFitMode.stretch:
        return 'Stretch fills the frame but may distort the image.';
      case ResizeFitMode.crop:
        return 'Crop keeps proportions and trims edges to fit.';
      case ResizeFitMode.fit:
        return 'Fit keeps proportions with letterbox padding.';
    }
  }
  Widget _buildPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => Row(
            children: [
              Text(
                'PREVIEW',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: primaryContainer,
                  borderRadius: BorderRadius.circular(20.w),
                ),
                child: Text(
                  '${controller.outputWidth} × ${controller.outputHeight}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Obx(() {
          final aspect = controller.previewAspectRatio.clamp(0.25, 4.0);
          final mode = controller.fitMode.value;
          final showCropOverlay =
              mode == ResizeFitMode.crop && controller.aspectRatioDiffers;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 220.h),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.w),
                child: AspectRatio(
                  aspectRatio: aspect,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildPreviewImage(mode),
                      if (showCropOverlay)
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _CropOverlayPainter(),
                            size: Size.infinite,
                          ),
                        ),
                      if (controller.isUpscale)
                        Positioned(
                          left: 8.w,
                          right: 8.w,
                          bottom: 8.h,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.55),
                              borderRadius: BorderRadius.circular(8.w),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: 14.w,
                                  color: const Color(0xFFFBBF24),
                                ),
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: Text(
                                    'Upscaled preview may look blurry',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
  Widget _buildPreviewImage(ResizeFitMode mode) {
    if (!controller.imageExists) {
      return Container(
        color: const Color(0xFF3A3A3C),
        child: Icon(
          Icons.image_rounded,
          size: 80.w,
          color: Colors.white.withOpacity(0.2),
        ),
      );
    }
    final file = File(controller.imagePath);
    switch (mode) {
      case ResizeFitMode.stretch:
        return Image.file(file, fit: BoxFit.fill);
      case ResizeFitMode.crop:
        return Image.file(file, fit: BoxFit.cover);
      case ResizeFitMode.fit:
        return ColoredBox(
          color: const Color(0xFF2C2C2E),
          child: Image.file(file, fit: BoxFit.contain),
        );
    }
  }
  Widget _buildCustomSizePanel() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16.w),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Width (px)',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    _buildPxField(
                      value: controller.widthText.value,
                      onChanged: controller.onWidthChanged,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 18.h, left: 10.w, right: 10.w),
                child: Obx(
                  () => GestureDetector(
                    onTap: controller.onLockToggle,
                    child: Container(
                      width: 30.w,
                      height: 30.w,
                      decoration: BoxDecoration(
                        color: primaryContainer,
                        borderRadius: BorderRadius.circular(8.w),
                      ),
                      child: Icon(
                        controller.isLocked.value
                            ? Icons.lock_rounded
                            : Icons.lock_open_rounded,
                        size: 14.w,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Height (px)',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    _buildPxField(
                      value: controller.heightText.value,
                      onChanged: controller.onHeightChanged,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionBtn(
                  Icons.rotate_left_rounded,
                  'Reset',
                  controller.onResetTap,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _buildQuickActionBtn(
                  Icons.swap_horiz_rounded,
                  'Swap',
                  controller.onSwapTap,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _buildQuickActionBtn(
                  Icons.open_in_full_rounded,
                  'Original Ratio',
                  controller.onOriginalRatioTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildPxField({
    required String value,
    required ValueChanged<String> onChanged,
    double? maxValue,
  }) {
    return MyTextField(
      value: value,
      onChange: onChanged,
      keyboardType: TextInputType.number,
      isInteger: true,
      maxValue: maxValue ?? _maxPixel.toDouble(),
      textAlign: TextAlign.center,
      bgColor: bgColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.w),
        borderSide: BorderSide(color: borderColor, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.w),
        borderSide: BorderSide(color: primaryColor, width: 1.5),
      ),
      padding: EdgeInsets.zero,
      textStyle: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
    );
  }
  Widget _buildQuickActionBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14.w, color: textSecondary),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildPresets() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPresetGroup('ID Photo', [
          ('1-inch Photo', 295, 413),
          ('2-inch Photo', 413, 579),
          ('ID Card', 358, 441),
          ('Passport', 390, 567),
        ]),
        SizedBox(height: 12.h),
        _buildPresetGroup('Social Media', [
          ('Profile Photo', 640, 640),
          ('Social Post', 1080, 1080),
          ('Instagram Portrait', 1080, 1350),
          ('TikTok / Reels', 1080, 1920),
          ('YouTube Thumbnail', 1280, 720),
        ]),
        SizedBox(height: 12.h),
        _buildPresetGroup('Aspect Ratio', [
          ('16:9 Landscape', 1920, 1080),
          ('9:16 Portrait', 1080, 1920),
          ('4:3 Landscape', 1600, 1200),
          ('1:1 Square', 1080, 1080),
        ]),
        SizedBox(height: 12.h),
        _buildPresetGroup('E-commerce', [
          ('Product Main', 800, 800),
          ('Product Detail', 750, 1000),
          ('Marketplace Square', 750, 750),
        ]),
      ],
    );
  }
  Widget _buildPresetGroup(String title, List<(String, int, int)> presets) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 8.h),
        GetBuilder<CompresslyResizeLogic>(
          builder: (_) => GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8.h,
              crossAxisSpacing: 8.w,
              childAspectRatio: 3.2,
            ),
            itemCount: presets.length,
            itemBuilder: (_, i) {
              final preset = presets[i];
              final isSelected = controller.selectedPreset.value == preset.$1;
              return GestureDetector(
                onTap: () =>
                    controller.onPresetTap(preset.$1, preset.$2, preset.$3),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryContainer : surfaceColor,
                    borderRadius: BorderRadius.circular(10.w),
                    border: Border.all(
                      color: isSelected ? primaryColor : borderColor,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        preset.$1,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? primaryColor : textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${preset.$2} × ${preset.$3}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: isSelected ? primaryColor : textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  Widget _buildOutputEstimate() {
    return Obx(() {
      final isUpscale = controller.isUpscale;
      return Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16.w),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.photo_size_select_large_rounded,
                  size: 16.w,
                  color: primaryColor,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    'Output: ${controller.outputWidth} × ${controller.outputHeight} · ${controller.fitModeLabel}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Row(
              children: [
                Icon(Icons.storage_rounded, size: 14.w, color: textSecondary),
                SizedBox(width: 6.w),
                Text(
                  'Est. size: ${controller.estimatedOutputSizeLabel}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  'Original: ${controller.originalSizeLabel}',
                  style: TextStyle(fontSize: 12.sp, color: textSecondary),
                ),
              ],
            ),
            if (isUpscale) ...[
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8.w),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 14.w,
                      color: const Color(0xFFF97316),
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        'Output is larger than original. Image may appear blurry.',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: const Color(0xFF9A3412),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
  Widget _buildProcessButton() {
    return Obx(
      () => Container(
        color: bgColor,
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        child: Column(
          children: [
            if (controller.hasImage) ...[
              GestureDetector(
                onTap:
                    controller.isProcessing.value || controller.isLoading.value
                    ? null
                    : () => controller.onAlsoCompressChanged(
                        !controller.alsoCompressAfter.value,
                      ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22.w,
                      height: 22.w,
                      child: Checkbox(
                        value: controller.alsoCompressAfter.value,
                        onChanged:
                            controller.isProcessing.value ||
                                controller.isLoading.value
                            ? null
                            : (v) =>
                                  controller.onAlsoCompressChanged(v ?? false),
                        activeColor: primaryColor,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        'Also compress after resize',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
            ],
            GestureDetector(
              onTap: controller.isProcessing.value || controller.isLoading.value
                  ? null
                  : controller.hasImage
                  ? controller.onProcessAndSave
                  : controller.onPickImage,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                  color:
                      controller.isProcessing.value ||
                          controller.isLoading.value
                      ? primaryColor.withOpacity(0.6)
                      : controller.hasImage
                      ? primaryColor
                      : primaryColor.withOpacity(0.85),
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
                        controller.hasImage
                            ? (controller.alsoCompressAfter.value
                                  ? Icons.compress_rounded
                                  : Icons.crop_rounded)
                            : Icons.photo_library_rounded,
                        size: 20.w,
                        color: Colors.white,
                      ),
                    SizedBox(width: 8.w),
                    Text(
                      controller.isProcessing.value
                          ? 'Processing...'
                          : controller.hasImage
                          ? (controller.alsoCompressAfter.value
                                ? 'Resize & Compress'
                                : 'Process & Save')
                          : 'Select Image',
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
          ],
        ),
      ),
    );
  }
}
class _CropOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final border = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawRect(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      border,
    );
    final grid = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      grid,
    );
    canvas.drawLine(
      Offset(size.width * 2 / 3, 0),
      Offset(size.width * 2 / 3, size.height),
      grid,
    );
    canvas.drawLine(
      Offset(0, size.height / 3),
      Offset(size.width, size.height / 3),
      grid,
    );
    canvas.drawLine(
      Offset(0, size.height * 2 / 3),
      Offset(size.width, size.height * 2 / 3),
      grid,
    );
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
