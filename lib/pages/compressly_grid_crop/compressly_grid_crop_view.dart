import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'compressly_grid_crop_logic.dart';
class CompresslyGridCropView extends GetView<CompresslyGridCropLogic> {
  const CompresslyGridCropView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildAppBar(),
          _buildControlPanel(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: Column(
                children: [
                  _buildSwitchImageRow(),
                  SizedBox(height: 12.h),
                  _buildLowResWarning(),
                  _buildPreview(),
                  _buildTileInfoPanel(),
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
          child: Column(
            children: [
              Row(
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
                    child: Text(
                      'Grid Crop',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: 36.w),
                ],
              ),
              SizedBox(height: 8.h),
              GetBuilder<CompresslyGridCropLogic>(
                builder: (_) => Obx(() {
                  final infoText = controller.canStartCrop
                      ? 'Original: ${controller.dimensionLabel} · ${controller.imageSizeLabel}'
                      : controller.isLoadingImage.value
                      ? 'Loading image...'
                      : 'No image selected';
                  return Container(
                    padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(10.w),
                      border: Border.all(color: borderColor, width: 0.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_rounded,
                          size: 14.w,
                          color: textSecondary,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          infoText,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildSwitchImageRow() {
    return Obx(
      () => GestureDetector(
        onTap: controller.isLoadingImage.value || controller.isProcessing.value
            ? null
            : controller.onPickImage,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: primaryContainer,
                  borderRadius: BorderRadius.circular(8.w),
                ),
                child: Icon(Icons.image_rounded, size: 16.w, color: primaryColor),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  controller.canStartCrop ? 'Switch Image' : 'Select Image',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18.w, color: const Color(0xFFC7C7CC)),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildControlPanel() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
      decoration: BoxDecoration(
        color: surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Divider(height: 1, color: const Color(0xFFF0F0F0)),
          SizedBox(height: 10.h),
          _buildPresetRow(),
          SizedBox(height: 10.h),
          Row(
            children: [
              SizedBox(
                width: 56.w,
                child: Text(
                  'Direction',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Obx(
                  () => Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFEFF4),
                      borderRadius: BorderRadius.circular(10.w),
                    ),
                    child: Row(
                      children: [
                        _buildToggleBtn(
                          0,
                          Icons.swap_vert_rounded,
                          'Vertical',
                          controller.selectedDirection.value,
                          controller.onDirectionTap,
                        ),
                        _buildToggleBtn(
                          1,
                          Icons.swap_horiz_rounded,
                          'Horizontal',
                          controller.selectedDirection.value,
                          controller.onDirectionTap,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              SizedBox(
                width: 56.w,
                child: Text(
                  'Grid',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Obx(
                  () => Row(
                    children: [
                      _buildGridBtn(
                        0,
                        '3×3',
                        '9 tiles',
                        controller.selectedGrid.value,
                        controller.onGridTap,
                      ),
                      SizedBox(width: 6.w),
                      _buildGridBtn(
                        1,
                        '3×2',
                        '6 tiles',
                        controller.selectedGrid.value,
                        controller.onGridTap,
                      ),
                      SizedBox(width: 6.w),
                      _buildGridBtn(
                        2,
                        '2×2',
                        '4 tiles',
                        controller.selectedGrid.value,
                        controller.onGridTap,
                      ),
                      SizedBox(width: 6.w),
                      _buildGridBtn(
                        3,
                        '3×1',
                        '3 tiles',
                        controller.selectedGrid.value,
                        controller.onGridTap,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildPresetRow() {
    return Row(
      children: [
        SizedBox(
          width: 56.w,
          child: Text(
            'Preset',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: CompresslyGridCropLogic.presets.map((preset) {
                  final isActive = controller.selectedPresetId.value == preset.id;
                  return Padding(
                    padding: EdgeInsets.only(
                      right: preset.id == CompresslyGridCropLogic.presets.last.id
                          ? 0
                          : 6.w,
                    ),
                    child: GestureDetector(
                      onTap: () => controller.onPresetTap(preset.id),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: isActive ? primaryContainer : Colors.transparent,
                          borderRadius: BorderRadius.circular(16.w),
                          border: Border.all(
                            color: isActive ? primaryColor : borderColor,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          preset.label,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: isActive ? primaryColor : textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildToggleBtn(
    int index,
    IconData icon,
    String label,
    int selected,
    void Function(int) onTap,
  ) {
    final isActive = selected == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          decoration: BoxDecoration(
            color: isActive ? surfaceColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8.w),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14.w,
                color: isActive ? textPrimary : textSecondary,
              ),
              SizedBox(width: 4.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: isActive ? textPrimary : textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildGridBtn(
    int index,
    String label,
    String sub,
    int selected,
    void Function(int) onTap,
  ) {
    final isActive = selected == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isActive ? primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(10.w),
            border: Border.all(
              color: isActive ? primaryColor : borderColor,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: isActive ? primaryColor : textPrimary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                sub,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  color: isActive ? primaryColor : textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildLowResWarning() {
    return GetBuilder<CompresslyGridCropLogic>(
      builder: (_) => Obx(() {
        final grid = controller.selectedGrid.value;
        final direction = controller.selectedDirection.value;
        if (!controller.isLowResolution) {
          return const SizedBox.shrink();
        }
        return Container(
          key: ValueKey('$grid-$direction'),
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: const Color(0xFFFED7AA)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 16.w,
                color: const Color(0xFFF97316),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Low resolution image. Each tile may appear blurry.',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF9A3412),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
  Widget _buildPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Preview',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: primaryContainer,
                  borderRadius: BorderRadius.circular(20.w),
                ),
                child: Text(
                  'Will cut into ${controller.tileCount} images',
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
        SizedBox(height: 12.h),
        Obx(() {
          final (cols, rows) = controller.gridShape;
          controller.selectedDirection.value;
          final hasImage = controller.canStartCrop;
          final isLoading = controller.isLoadingImage.value;
          final aspectRatio = hasImage &&
                  controller.imageWidth > 0 &&
                  controller.imageHeight > 0
              ? controller.imageWidth / controller.imageHeight
              : 3 / 4;
          return GestureDetector(
            onTap: !hasImage && !isLoading ? controller.onPickImage : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: 360.h,
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.w),
                  child: AspectRatio(
                    aspectRatio: aspectRatio,
                    child: Stack(
                      children: [
                        Positioned.fill(child: _buildCropPreviewImage()),
                        if (hasImage) _buildCropRegionOverlay(cols, rows),
                        if (isLoading)
                          Positioned.fill(
                            child: Container(
                              color: const Color(0xFF3A3A3C),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              ),
                            ),
                          ),
                        if (!hasImage && !isLoading)
                          Positioned.fill(
                            child: Container(
                              color: const Color(0xFF3A3A3C),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_rounded,
                                    size: 48.w,
                                    color: Colors.white.withValues(alpha: 0.5),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Tap to select an image',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white.withValues(alpha: 0.7),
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
            ),
          );
        }),
      ],
    );
  }
  Widget _buildTileInfoPanel() {
    return GetBuilder<CompresslyGridCropLogic>(
      builder: (_) => Obx(() {
        controller.selectedGrid.value;
        controller.selectedDirection.value;
        controller.selectedPresetId.value;
        controller.selectedTileIndex.value;
        controller.isLoadingImage.value;
        if (!controller.canStartCrop) return const SizedBox.shrink();
        final qualityHint = controller.tileQualityHint;
        final presetHint = controller.activePresetHint;
        return Container(
          margin: EdgeInsets.only(top: 12.h),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(10.w),
                ),
                child: Icon(Icons.straighten_rounded, size: 20.w, color: primaryColor),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.selectedTileLabel,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      controller.estimatedTileSizeLabel,
                      style: TextStyle(fontSize: 12.sp, color: textSecondary, fontWeight: FontWeight.w500),
                    ),
                    if (qualityHint.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Icon(
                            controller.isLowResolution ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                            size: 12.w,
                            color: controller.isLowResolution ? const Color(0xFFF97316) : const Color(0xFF16A34A),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              qualityHint,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: controller.isLowResolution ? const Color(0xFFF97316) : const Color(0xFF16A34A),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (presetHint.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        presetHint,
                        style: TextStyle(fontSize: 11.sp, color: textSecondary),
                      ),
                    ],
                    SizedBox(height: 4.h),
                    Text(
                      'Tap a tile in preview to inspect',
                      style: TextStyle(fontSize: 11.sp, color: textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
  Widget _buildCropPreviewImage() {
    if (!controller.canStartCrop || controller.isLoadingImage.value) {
      return const SizedBox.shrink();
    }
    return Image.file(
      File(controller.imagePath),
      width: double.infinity,
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
    );
  }
  Widget _buildCropRegionOverlay(int cols, int rows) {
    return Positioned.fill(
      child: Stack(
        children: [
          ..._buildGridLines(cols, rows),
          ..._buildTileOverlays(cols, rows),
        ],
      ),
    );
  }
  List<Widget> _buildGridLines(int cols, int rows) {
    final lines = <Widget>[];
    for (var i = 1; i < cols; i++) {
      lines.add(
        Positioned.fill(
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: i / cols,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 1.5,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ),
        ),
      );
    }
    for (var i = 1; i < rows; i++) {
      lines.add(
        Positioned.fill(
          child: FractionallySizedBox(
            alignment: Alignment.topCenter,
            heightFactor: i / rows,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 1.5,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ),
        ),
      );
    }
    return lines;
  }
  List<Widget> _buildTileOverlays(int cols, int rows) {
    return [
      LayoutBuilder(
        builder: (context, constraints) {
          return Obx(() {
            final selected = controller.selectedTileIndex.value;
            final tileW = constraints.maxWidth / cols;
            final tileH = constraints.maxHeight / rows;
            final overlays = <Widget>[];
            var num = 1;
            for (var r = 0; r < rows; r++) {
              for (var c = 0; c < cols; c++) {
                final index = num;
                final isSelected = selected == index;
                overlays.add(
                  Positioned(
                    top: r * tileH,
                    left: c * tileW,
                    width: tileW,
                    height: tileH,
                    child: GestureDetector(
                      onTap: () => controller.onTileTap(index),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? primaryColor
                                : Colors.transparent,
                            width: 2.5,
                          ),
                          color: isSelected
                              ? primaryColor.withValues(alpha: 0.12)
                              : Colors.transparent,
                        ),
                        padding: EdgeInsets.all(6.w),
                        alignment: Alignment.topLeft,
                        child: Container(
                          width: 22.w,
                          height: 22.w,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                : Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(11.w),
                          ),
                          child: Center(
                            child: Text(
                              '$index',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
                num++;
              }
            }
            return Stack(children: overlays);
          });
        },
      ),
    ];
  }
  Widget _buildStartButton() {
    return Obx(() {
      final canStart =
          controller.canStartCrop && !controller.isProcessing.value;
      return Container(
        color: bgColor,
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        child: GestureDetector(
          onTap: canStart ? controller.onStartCrop : null,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: controller.isProcessing.value
                  ? primaryColor.withOpacity(0.6)
                  : canStart
                  ? primaryColor
                  : primaryColor.withOpacity(0.4),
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
                    Icons.grid_view_rounded,
                    size: 20.w,
                    color: Colors.white,
                  ),
                SizedBox(width: 8.w),
                Text(
                  controller.isProcessing.value
                      ? 'Processing...'
                      : 'Start Crop (${controller.tileCount} images)',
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
