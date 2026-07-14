import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../components/text_field.dart';
import '../../main.dart';
import '../../utils/compressly_target_size_helper.dart';
import 'compressly_compress_to_size_logic.dart';
class CompresslyCompressToSizeView
    extends GetView<CompresslyCompressToSizeLogic> {
  const CompresslyCompressToSizeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
              child: Column(
                children: [
                  _buildSwitchFileRow(),
                  SizedBox(height: 12.h),
                  _buildFilePreview(),
                  SizedBox(height: 16.h),
                  _buildTargetInfoCard(),
                ],
              ),
            ),
          ),
          _buildActionButtons(),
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
                child: Text(
                  'Compress to Size',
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
        ),
      ),
    );
  }
  Widget _buildSwitchFileRow() {
    return Obx(
      () => GestureDetector(
        onTap: controller.onPickFile,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(
                controller.isVideo
                    ? Icons.videocam_rounded
                    : controller.isAudio
                        ? Icons.music_note_rounded
                        : Icons.image_rounded,
                size: 18.w,
                color: const Color(0xFF8B5CF6),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  controller.switchFileLabel,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 16.w, color: primaryColor),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildFilePreview() {
    return Obx(() {
      final path = controller.filePath.value;
      final canPlay = controller.isVideo || controller.isAudio;
      return GestureDetector(
        onTap: (canPlay || path.isEmpty) && !controller.isMediaLoading.value
            ? controller.onPreviewTap
            : null,
        child: Container(
          height: 180.h,
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E),
            borderRadius: BorderRadius.circular(16.w),
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.w),
                child: _buildPreviewContent(path),
              ),
              if (path.isNotEmpty)
                Positioned(
                  bottom: 12.h,
                  left: 12.w,
                  right: 12.w,
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(8.w),
                        ),
                        child: Text(
                          controller.originalSizeLabel,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (!controller.isVideo &&
                          controller.imageFormat.value.isNotEmpty) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(8.w),
                          ),
                          child: Text(
                            controller.imageFormat.value,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              if (path.isEmpty)
                Positioned.fill(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          controller.isVideo
                              ? Icons.video_library_outlined
                              : controller.isAudio
                                  ? Icons.music_note_outlined
                                  : Icons.add_photo_alternate_outlined,
                          size: 32.w,
                          color: Colors.white.withOpacity(0.5),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          controller.emptyStateHint,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (path.isNotEmpty && controller.isMediaLoading.value)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(16.w),
                    ),
                    child: Center(
                      child: SizedBox(
                        width: 28.w,
                        height: 28.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
  Widget _buildPreviewContent(String path) {
    if (path.isEmpty || !File(path).existsSync()) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF3A3A3C),
        child: Icon(
          controller.isVideo
              ? Icons.videocam_rounded
              : controller.isAudio
                  ? Icons.music_note_rounded
                  : Icons.image_rounded,
          size: 56.w,
          color: Colors.white.withOpacity(0.3),
        ),
      );
    }
    if (controller.isAudio) {
      return Obx(
        () => Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xFF3A3A3C),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                controller.isAudioPlaying.value
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_filled_rounded,
                size: 48.w,
                color: Colors.white.withOpacity(0.8),
              ),
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  controller.fileName.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (controller.isVideo) {
      return Obx(
        () {
          if (controller.isVideoReady.value &&
              controller.videoController != null) {
            final video = controller.videoController!;
            return Stack(
              fit: StackFit.expand,
              children: [
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: video.value.size.width,
                    height: video.value.size.height,
                    child: VideoPlayer(video),
                  ),
                ),
                if (!controller.isVideoPlaying.value)
                  Center(
                    child: Icon(
                      Icons.play_circle_filled_rounded,
                      size: 48.w,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
              ],
            );
          }
          return Container(
            width: double.infinity,
            height: double.infinity,
            color: const Color(0xFF3A3A3C),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.play_circle_outline_rounded,
                  size: 48.w,
                  color: Colors.white.withOpacity(0.8),
                ),
                SizedBox(height: 8.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    controller.fileName.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Tap to play',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withOpacity(0.45),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
    return Image.file(
      File(path),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF3A3A3C),
        child: Icon(
          Icons.broken_image_outlined,
          size: 48.w,
          color: Colors.white.withOpacity(0.4),
        ),
      ),
    );
  }
  Widget _buildTargetInfoCard() {
    return Obx(
      () => Container(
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
                Icon(
                  Icons.gps_fixed_rounded,
                  size: 16.w,
                  color: const Color(0xFF8B5CF6),
                ),
                SizedBox(width: 6.w),
                Text(
                  'Target Info',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _buildScenarioPresets(),
            SizedBox(height: 16.h),
            _buildTargetSizeSelector(),
            if (controller.showFeasibilityMeter) ...[
              SizedBox(height: 16.h),
              _buildFeasibilityMeter(),
            ],
            if (controller.showSuggestion) ...[
              SizedBox(height: 12.h),
              _buildSmartSuggestion(),
            ],
            if (controller.fileName.value.isNotEmpty) ...[
              Divider(height: 24.h, color: const Color(0xFFF0F0F0)),
              _buildInfoRow(
                'File Name',
                child: Text(
                  controller.fileName.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
            Divider(height: 24.h, color: const Color(0xFFF0F0F0)),
            _buildInfoRow(
              'Original Size',
              child: Text(
                controller.originalSizeLabel,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ),
            if (controller.isImage && controller.imageWidth.value > 0) ...[
              Divider(height: 24.h, color: const Color(0xFFF0F0F0)),
              _buildInfoRow(
                'Resolution',
                child: Text(
                  '${controller.imageWidth.value} × ${controller.imageHeight.value}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
            Divider(height: 24.h, color: const Color(0xFFF0F0F0)),
            _buildInfoRow(
              'Recommended Strategy',
              child: Text(
                controller.recommendedStrategy.value,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated Output',
                        style: TextStyle(fontSize: 11.sp, color: textSecondary),
                      ),
                      Text(
                        controller.estimatedOutput,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  if (controller.targetKb.value > 0)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: controller.alreadyMeetsTarget.value
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFF3F0FF),
                        borderRadius: BorderRadius.circular(8.w),
                      ),
                      child: Text(
                        controller.alreadyMeetsTarget.value
                            ? 'Already meets target'
                            : 'Target: ${controller.targetSizeLabel}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: controller.alreadyMeetsTarget.value
                              ? const Color(0xFF15803D)
                              : const Color(0xFF8B5CF6),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildTargetSizeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Target Size',
          style: TextStyle(fontSize: 14.sp, color: textSecondary),
        ),
        SizedBox(height: 10.h),
        Obx(
          () => Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: controller.presetSizes.map((kb) {
              final selected = !controller.isCustomTarget.value &&
                  controller.selectedScenarioId.value.isEmpty &&
                  controller.targetKb.value == kb;
              return GestureDetector(
                onTap: () => controller.onTargetSizeTap(kb),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF8B5CF6)
                        : const Color(0xFFF3F0FF),
                    borderRadius: BorderRadius.circular(10.w),
                  ),
                  child: Text(
                    controller.formatSize(kb),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : const Color(0xFF8B5CF6),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => MyTextField(
                  value: controller.customSizeText.value,
                  onChange: controller.onCustomSizeChanged,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  isNumber: true,
                  hintText: 'Custom size',
                  bgColor: bgColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.w),
                    borderSide: BorderSide.none,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  textStyle: TextStyle(fontSize: 14.sp, color: textPrimary),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Obx(
              () => GestureDetector(
                onTap: controller.toggleCustomSizeUnit,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: primaryContainer,
                    borderRadius: BorderRadius.circular(10.w),
                  ),
                  child: Text(
                    controller.customSizeUnit.value,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: controller.onCustomSizeConfirm,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(10.w),
                ),
                child: Text(
                  'OK',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        _buildRecentTargets(),
        Obx(() {
          if (!controller.isCustomTarget.value || controller.targetKb.value <= 0) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Text(
              'Custom: ${controller.targetSizeLabel}',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF8B5CF6),
              ),
            ),
          );
        }),
      ],
    );
  }
  Widget _buildScenarioPresets() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Scenarios',
            style: TextStyle(fontSize: 14.sp, color: textSecondary),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 72.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.scenarios.length,
              separatorBuilder: (_, __) => SizedBox(width: 8.w),
              itemBuilder: (_, index) {
                final scenario = controller.scenarios[index];
                final selected =
                    controller.selectedScenarioId.value == scenario.id;
                return GestureDetector(
                  onTap: () => controller.onScenarioTap(scenario),
                  child: Container(
                    width: 140.w,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF8B5CF6)
                          : surfaceColor,
                      borderRadius: BorderRadius.circular(12.w),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFF8B5CF6)
                            : borderColor,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scenario.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : textPrimary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          scenario.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: selected
                                ? Colors.white.withOpacity(0.8)
                                : textSecondary,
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
      ),
    );
  }
  Widget _buildFeasibilityMeter() {
    return Obx(() {
      final status = controller.feasibilityStatus.value;
      final color = _feasibilityColor(status);
      final progress = controller.feasibilityProgress.value;
      final minRatio = controller.fileBytes.value > 0
          ? (controller.minAchievableKb.value * 1024 / controller.fileBytes.value)
              .clamp(0.0, 1.0)
          : 0.0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Feasibility',
            style: TextStyle(fontSize: 14.sp, color: textSecondary),
          ),
          SizedBox(height: 10.h),
          Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 8.h,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(4.w),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress.clamp(0.05, 1.0),
                child: Container(
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4.w),
                  ),
                ),
              ),
              if (minRatio > 0 && minRatio < 1)
                Align(
                  alignment: Alignment(minRatio * 2 - 1, 0),
                  child: Container(
                    width: 2.w,
                    height: 14.h,
                    color: const Color(0xFFEA580C),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Original',
                style: TextStyle(fontSize: 11.sp, color: textSecondary),
              ),
              Text(
                'Target',
                style: TextStyle(fontSize: 11.sp, color: textSecondary),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            controller.feasibilityHint.value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      );
    });
  }
  Color _feasibilityColor(FeasibilityStatus status) {
    switch (status) {
      case FeasibilityStatus.alreadyMet:
      case FeasibilityStatus.reachable:
        return const Color(0xFF15803D);
      case FeasibilityStatus.tight:
        return const Color(0xFFEA580C);
      case FeasibilityStatus.unlikely:
        return const Color(0xFFDC2626);
      case FeasibilityStatus.none:
        return textDisabled;
    }
  }
  Widget _buildSmartSuggestion() {
    return Obx(
      () => Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: primaryContainer,
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Row(
          children: [
            Icon(Icons.lightbulb_outline_rounded, size: 18.w, color: primaryColor),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                'Suggested: ${controller.suggestedTargetLabel}',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: controller.onApplySuggestion,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(8.w),
                ),
                child: Text(
                  'Apply',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildRecentTargets() {
    return Obx(() {
      if (controller.recentTargets.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.only(top: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent',
              style: TextStyle(fontSize: 12.sp, color: textSecondary),
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: controller.recentTargets.map((kb) {
                final selected = !controller.isCustomTarget.value &&
                    controller.selectedScenarioId.value.isEmpty &&
                    controller.targetKb.value == kb;
                return GestureDetector(
                  onTap: () => controller.onRecentTargetTap(kb),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? primaryContainer : bgColor,
                      borderRadius: BorderRadius.circular(8.w),
                      border: Border.all(
                        color: selected ? primaryColor : borderColor,
                      ),
                    ),
                    child: Text(
                      controller.formatSize(kb),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: selected ? primaryColor : textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildInfoRow(String label, {required Widget child}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(fontSize: 14.sp, color: textSecondary),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          flex: 3,
          child: Align(
            alignment: Alignment.centerRight,
            child: child,
          ),
        ),
      ],
    );
  }
  Widget _buildActionButtons() {
    return Obx(() {
      final processing = controller.isProcessing.value;
      final meetsTarget = controller.alreadyMeetsTarget.value;
      final hasFile = controller.filePath.value.isNotEmpty;
      String label;
      if (processing) {
        label = 'Compressing...';
      } else if (meetsTarget && hasFile) {
        label = 'Export Original';
      } else {
        label = 'Start Compress';
      }
      return Container(
        color: bgColor,
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        child: GestureDetector(
          onTap: processing ? null : controller.onStartCompressTap,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: processing
                  ? primaryColor.withOpacity(0.4)
                  : primaryColor,
              borderRadius: BorderRadius.circular(16.w),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (processing)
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
                    meetsTarget && hasFile
                        ? Icons.upload_file_rounded
                        : Icons.gps_fixed_rounded,
                    size: 20.w,
                    color: Colors.white,
                  ),
                SizedBox(width: 8.w),
                Text(
                  label,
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
