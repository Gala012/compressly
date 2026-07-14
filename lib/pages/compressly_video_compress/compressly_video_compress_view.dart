import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../main.dart';
import 'compressly_video_compress_logic.dart';
class CompresslyVideoCompressView extends GetView<CompresslyVideoCompressLogic> {
  const CompresslyVideoCompressView({super.key});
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
                  _buildSwitchVideoRow(),
                  SizedBox(height: 12.h),
                  _buildVideoPreview(),
                  SizedBox(height: 16.h),
                  _buildAnalysisCard(),
                  SizedBox(height: 16.h),
                  _buildResolutionCard(),
                  SizedBox(height: 16.h),
                  _buildQualityCard(),
                  SizedBox(height: 16.h),
                  _buildFormatCard(),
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
                  'Video Compress',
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
  Widget _buildSwitchVideoRow() {
    return Obx(
      () => GestureDetector(
        onTap: controller.onPickVideo,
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
                Icons.videocam_rounded,
                size: 18.w,
                color: secondaryColor,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  controller.switchVideoLabel,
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
  Widget _buildVideoPreview() {
    return Obx(() {
      final path = controller.videoPath.value;
      final hasVideo = controller.hasVideo;
      final isLoading = controller.isMediaLoading.value;
      final isPlaying = controller.isVideoPlaying.value;
      final isReady = controller.isVideoReady.value;
      return GestureDetector(
        onTap: !isLoading ? controller.onPreviewTap : null,
        child: Container(
          height: 200.h,
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(16.w),
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.w),
                child: _buildPreviewContent(path, isReady),
              ),
              if (hasVideo && !isLoading && !isPlaying)
                Center(
                  child: Container(
                    width: 56.w,
                    height: 56.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(28.w),
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 30.w,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (path.isEmpty)
                Positioned.fill(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.video_library_outlined,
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
              if (path.isNotEmpty && isLoading)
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
              if (hasVideo)
                Positioned(
                  bottom: 12.h,
                  left: 12.w,
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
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
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: secondaryContainer,
                          borderRadius: BorderRadius.circular(6.w),
                        ),
                        child: Text(
                          controller.videoFormat.value.isEmpty
                              ? '-'
                              : controller.videoFormat.value,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                            color: secondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (hasVideo)
                Positioned(
                  bottom: 12.h,
                  right: 12.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: Text(
                      controller.durationLabel,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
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
  Widget _buildPreviewContent(String path, bool isReady) {
    if (path.isEmpty || !File(path).existsSync()) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF1A1A1A),
        child: Icon(
          Icons.videocam_rounded,
          size: 56.w,
          color: Colors.white.withOpacity(0.3),
        ),
      );
    }
    if (isReady && controller.videoController != null) {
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
        ],
      );
    }
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF1A1A1A),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.play_circle_outline_rounded,
            size: 48.w,
            color: Colors.white.withOpacity(0.35),
          ),
          if (controller.fileName.value.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                controller.fileName.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
            ),
          ],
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
  }
  Widget _buildAnalysisCard() {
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
              Icon(Icons.bar_chart_rounded, size: 16.w, color: secondaryColor),
              SizedBox(width: 6.w),
              Text(
                'Video Analysis',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: _paramCell('Resolution', controller.resolutionLabel),
                ),
                Expanded(
                  child: _paramCell('Duration', controller.durationLabel),
                ),
                Expanded(
                  child: _paramCell('Frame Rate', controller.frameRateLabel),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Obx(
            () => Row(
              children: [
                Expanded(child: _paramCell('Bitrate', controller.bitrateLabel)),
                Expanded(
                  child: _paramCell('Video Codec', controller.videoCodecLabel),
                ),
                Expanded(
                  child: _paramCell('Audio Codec', controller.audioCodecLabel),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Obx(
            () => Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12.w),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Before',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: textSecondary,
                              ),
                            ),
                            Text(
                              controller.originalSizeLabel,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 12.w,
                          color: textSecondary,
                        ),
                        SizedBox(width: 8.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estimated',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: textSecondary,
                              ),
                            ),
                            Text(
                              controller.estimatedSizeLabel,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (controller.canSaveEstimate)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(20.w),
                      ),
                      child: Text(
                        controller.savingsLabel,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF15803D),
                        ),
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
  Widget _paramCell(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11.sp, color: textSecondary)),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
        ),
      ],
    );
  }
  Widget _buildResolutionCard() {
    return Obx(() {
      final options = controller.resolutionOptions;
      return _buildOptionCard(
        'Output Resolution',
        options,
        controller.selectedResolution,
        onTap: controller.onResolutionTap,
      );
    });
  }
  Widget _buildQualityCard() {
    const options = [
      ('High Quality', 'Higher bitrate, larger file', null),
      ('Balanced', 'Recommended', null),
      ('Small Size', 'Lower bitrate, smallest file', null),
    ];
    return _buildOptionCard(
      'Video Quality',
      options,
      controller.selectedQuality,
      recommendedIndex: 1,
      onTap: controller.onQualityTap,
    );
  }
  Widget _buildFormatCard() {
    const options = [
      ('MP4 (H.264)', 'Best compatibility, recommended', null),
      ('MP4 (H.265 / HEVC)', 'Smaller size, some old devices unsupported', null),
    ];
    return _buildOptionCard(
      'Output Format',
      options,
      controller.selectedFormat,
      onTap: controller.onFormatTap,
    );
  }
  Widget _buildOptionCard(
    String title,
    List<(String, String, String?)> options,
    RxInt selectedObs, {
    int? recommendedIndex,
    required void Function(int index) onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18.w),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
          ),
          ...List.generate(options.length, (i) {
            return Column(
              children: [
                Obx(() {
                  final isSelected = selectedObs.value == i;
                  return GestureDetector(
                    onTap: () => onTap(i),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 20.w,
                            height: 20.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? primaryColor : borderColor,
                                width: 2,
                              ),
                              color: isSelected
                                  ? primaryColor
                                  : Colors.transparent,
                            ),
                            child: isSelected
                                ? Center(
                                    child: Container(
                                      width: 7.w,
                                      height: 7.w,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  options[i].$1,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: textPrimary,
                                  ),
                                ),
                                Text(
                                  i == 1 && recommendedIndex == 1
                                      ? 'Recommended'
                                      : options[i].$2,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: i == 1 && recommendedIndex == 1
                                        ? primaryColor
                                        : textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (options[i].$3 != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(6.w),
                              ),
                              child: Text(
                                options[i].$3!,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
                if (i < options.length - 1)
                  Divider(
                    height: 1,
                    color: const Color(0xFFF0F0F0),
                    indent: 16.w,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
  Widget _buildStartButton() {
    return Obx(() {
      final processing = controller.isProcessing.value;
      final disabled = processing || !controller.hasVideo;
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
                  ? primaryColor.withOpacity(0.35)
                  : processing
                  ? primaryColor.withOpacity(0.6)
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
                  Icon(Icons.bolt_rounded, size: 20.w, color: Colors.white),
                SizedBox(width: 8.w),
                Text(
                  processing ? 'Compressing...' : 'Start Compress',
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
