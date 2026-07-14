import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'compressly_audio_compress_logic.dart';
class CompresslyAudioCompressView extends GetView<CompresslyAudioCompressLogic> {
  const CompresslyAudioCompressView({super.key});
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
                  _buildSwitchAudioRow(),
                  SizedBox(height: 12.h),
                  _buildAudioPreview(),
                  SizedBox(height: 16.h),
                  _buildAnalysisCard(),
                  SizedBox(height: 16.h),
                  _buildFormatCard(),
                  SizedBox(height: 16.h),
                  _buildQualityCard(),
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
                  'Audio Compress',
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
  Widget _buildSwitchAudioRow() {
    return Obx(
      () => GestureDetector(
        onTap: controller.onPickAudio,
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
                Icons.music_note_rounded,
                size: 18.w,
                color: const Color(0xFF8B5CF6),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  controller.switchAudioLabel,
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
  Widget _buildAudioPreview() {
    return Obx(() {
      final path = controller.audioPath.value;
      final hasAudio = controller.hasAudio;
      final isLoading = controller.isMediaLoading.value;
      final isPlaying = controller.isAudioPlaying.value;
      return GestureDetector(
        onTap: !isLoading ? controller.onPreviewTap : null,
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
                child: _buildPreviewContent(path, isPlaying),
              ),
              if (path.isEmpty)
                Positioned.fill(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.music_note_outlined,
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
              if (hasAudio)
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
                          controller.audioFormat.value.isEmpty
                              ? '-'
                              : controller.audioFormat.value,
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
              if (hasAudio)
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
  Widget _buildPreviewContent(String path, bool isPlaying) {
    if (path.isEmpty || !File(path).existsSync()) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF3A3A3C),
        child: Icon(
          Icons.music_note_rounded,
          size: 56.w,
          color: Colors.white.withOpacity(0.3),
        ),
      );
    }
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isPlaying
                ? Icons.pause_circle_filled_rounded
                : Icons.play_circle_filled_rounded,
            size: 48.w,
            color: Colors.white.withOpacity(0.9),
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
                color: Colors.white.withOpacity(0.85),
              ),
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
              Icon(
                Icons.bar_chart_rounded,
                size: 16.w,
                color: const Color(0xFF8B5CF6),
              ),
              SizedBox(width: 6.w),
              Text(
                'Audio Analysis',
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
                  child: _paramCell('Duration', controller.durationLabel),
                ),
                Expanded(
                  child: _paramCell('Bitrate', controller.bitrateLabel),
                ),
                Expanded(
                  child: _paramCell('Sample Rate', controller.sampleRateLabel),
                ),
                Expanded(
                  child: _paramCell('Channels', controller.channelsLabel),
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
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.sp, color: textSecondary),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
        ),
      ],
    );
  }
  Widget _buildFormatCard() {
    const options = [
      ('MP3', 'Best compatibility', null),
      ('AAC / M4A', 'Apple ecosystem, better quality', null),
      ('Keep Original Format', 'Adjust bitrate only, fastest', null),
    ];
    return _buildOptionCard(
      'Output Format',
      options,
      controller.selectedFormat,
      onTap: controller.onFormatTap,
    );
  }
  Widget _buildQualityCard() {
    const options = [
      ('High Quality', '320 kbps (MP3) / 256 kbps (AAC)', null),
      ('Standard', '192 kbps · Recommended', null),
      ('Small Size', '128 kbps', null),
      ('Tiny Size', '64 kbps · Voice/Podcast', null),
    ];
    return _buildOptionCard(
      'Audio Quality / Bitrate',
      options,
      controller.selectedQuality,
      recommendedIndex: 1,
      onTap: controller.onQualityTap,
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
      final disabled = processing || !controller.hasAudio;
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
