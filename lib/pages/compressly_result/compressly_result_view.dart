import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:video_player/video_player.dart';
import '../../components/compressly_compare_slider.dart';
import '../../main.dart';
import 'compressly_result_logic.dart';
class CompresslyResultView extends GetView<CompresslyResultLogic> {
  const CompresslyResultView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Obx(() {
        if (controller.isPageLoading.value) {
          return Column(
            children: [
              _buildAppBar(showToggle: false),
              Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: primaryColor),
                ),
              ),
            ],
          );
        }
        if (!controller.hasValidResult) {
          return Column(
            children: [
              _buildAppBar(showToggle: false),
              Expanded(child: _buildEmptyState()),
            ],
          );
        }
        return controller.isBatchMode ? _buildBatchBody() : _buildSingleBody();
      }),
    );
  }
  Widget _buildSingleBody() {
    return Column(
      children: [
        _buildAppBar(showToggle: !controller.isMediaResult),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
            child: Column(
              children: [
                _buildSuccessBanner(),
                SizedBox(height: 16.h),
                if (controller.isMediaResult)
                  _buildMediaComparisonPreview()
                else
                  _buildResultPreview(),
                SizedBox(height: 16.h),
                _buildSizeComparisonCard(),
                SizedBox(height: 16.h),
                _buildDetailsCard(),
                SizedBox(height: 8.h),
                _buildPreviewHint(),
              ],
            ),
          ),
        ),
        _buildActionButtons(),
      ],
    );
  }
  Widget _buildBatchBody() {
    return Column(
      children: [
        _buildAppBar(showToggle: false),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
            child: Column(
              children: [
                _buildBatchSuccessBanner(),
                SizedBox(height: 16.h),
                _buildBatchStatsRow(),
                SizedBox(height: 16.h),
                _buildBatchSizeCard(),
                SizedBox(height: 16.h),
                _buildBatchDetailsCard(),
                SizedBox(height: 16.h),
                _buildBatchImageList(),
                SizedBox(height: 8.h),
                _buildPreviewHint(isBatch: true),
              ],
            ),
          ),
        ),
        _buildActionButtons(saveLabel: 'Save All', shareLabel: 'Share All'),
      ],
    );
  }
  Widget _buildAppBar({required bool showToggle}) {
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
                  controller.featureTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ),
              showToggle && controller.hasValidResult
                  ? Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFEFF4),
                        borderRadius: BorderRadius.circular(10.w),
                      ),
                      child: Row(
                        children: [
                          _buildToggleBtn(false, 'Original'),
                          _buildToggleBtn(true, 'Result'),
                        ],
                      ),
                    )
                  : SizedBox(width: 36.w),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildToggleBtn(bool isResult, String label) {
    return Obx(() {
      final isActive = controller.showResult.value == isResult;
      return GestureDetector(
        onTap: () => controller.onToggleShowResult(isResult),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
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
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: isActive ? textPrimary : textSecondary,
            ),
          ),
        ),
      );
    });
  }
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 48.w, color: textDisabled),
            SizedBox(height: 12.h),
            Text(
              'Result not available',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'The output file could not be found. Please go back and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildBatchSuccessBanner() {
    return Obx(() {
      final saved = controller.isSaved.value;
      final count = controller.batchItems.length;
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: saved
                ? [const Color(0xFF3B82F6), const Color(0xFF2563EB)]
                : [const Color(0xFF22C55E), const Color(0xFF16A34A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16.w),
        ),
        child: Row(
          children: [
            Icon(
              saved ? Icons.download_done_rounded : Icons.check_circle_rounded,
              size: 28.w,
              color: Colors.white,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    saved ? 'All Saved!' : 'Complete!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                    ),
                  ),
                  Text(
                    saved
                        ? '$count images saved to your photo album'
                        : '$count images converted · Tap Save All to keep',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildBatchStatsRow() {
    return Obx(() {
      controller.dataVersion.value;
      return Row(
        children: [
          Expanded(
            child: _buildBatchStatCard(
              '${controller.batchItems.length}',
              'Files',
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildBatchStatCard(
              controller.totalInputSizeLabel,
              'Before',
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildBatchStatCard(
              controller.totalOutputSizeLabel,
              'After',
            ),
          ),
        ],
      );
    });
  }
  Widget _buildBatchStatCard(String value, String label) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14.w),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.sp, color: textSecondary),
          ),
        ],
      ),
    );
  }
  Widget _buildBatchSizeCard() {
    return Obx(() {
      controller.dataVersion.value;
      return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18.w),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Size Comparison',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: controller.batchSavedLabel == 'No savings'
                      ? const Color(0xFFF3F4F6)
                      : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(20.w),
                ),
                child: Text(
                  controller.batchSavedLabel,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: controller.batchSavedLabel == 'No savings'
                        ? textSecondary
                        : const Color(0xFF15803D),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildSizeBar(
            'Before',
            controller.totalInputSizeLabel,
            1.0,
            const Color(0xFFE5E5EA),
            textPrimary,
          ),
          SizedBox(height: 12.h),
          _buildSizeBar(
            'After',
            controller.totalOutputSizeLabel,
            controller.batchSizeRatio,
            primaryColor,
            primaryColor,
          ),
        ],
      ),
    );
    });
  }
  Widget _buildBatchDetailsCard() {
    return Obx(() {
      controller.dataVersion.value;
      final rows = <(String, String, Color)>[
        ('Total Before', controller.totalInputSizeLabel, textPrimary),
        ('Total After', controller.totalOutputSizeLabel, primaryColor),
        ('Space Saved', controller.batchSpaceSaved, const Color(0xFF22C55E)),
      ];
      return Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(18.w),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: List.generate(rows.length, (i) {
            final row = rows[i];
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        row.$1,
                        style: TextStyle(fontSize: 14.sp, color: textSecondary),
                      ),
                      Text(
                        row.$2,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: row.$3,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < rows.length - 1)
                  Divider(height: 1, color: const Color(0xFFF0F0F0)),
              ],
            );
          }),
        ),
      );
    });
  }
  Widget _buildBatchImageList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Converted Images',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        ...controller.batchItems.map(_buildBatchImageItem),
      ],
    );
  }
  Widget _buildBatchImageItem(BatchResultItem item) {
    final saved = item.inputBytes > 0 && item.outputBytes < item.inputBytes;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18.w),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: item.outputExists && controller.isImagePath(item.outputPath)
                ? () => _showFullPreview(item.outputPath)
                : null,
            child: SizedBox(
              height: 160.h,
              width: double.infinity,
              child: item.outputExists
                  ? controller.isImagePath(item.outputPath)
                      ? Image.file(
                          File(item.outputPath),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _buildBrokenImagePreview(double.infinity, 160.h),
                        )
                      : _buildMediaPreview(
                          path: item.outputPath,
                          width: double.infinity,
                          height: 160.h,
                          formatLabel: item.outputFormat,
                        )
                  : Container(
                      color: const Color(0xFF3A3A3C),
                      child: Icon(
                        Icons.image_rounded,
                        size: 64.w,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${item.originalFormat} → ${item.outputFormat}',
                  style: TextStyle(fontSize: 12.sp, color: textSecondary),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${item.inputSizeLabel} → ${item.outputSizeLabel}${saved ? ' · ${item.savedLabel}' : ''}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: saved ? const Color(0xFF15803D) : textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSuccessBanner() {
    return Obx(() {
      final saved = controller.isSaved.value;
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: saved
                ? [const Color(0xFF3B82F6), const Color(0xFF2563EB)]
                : [const Color(0xFF22C55E), const Color(0xFF16A34A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16.w),
        ),
        child: Row(
          children: [
            Icon(
              saved ? Icons.download_done_rounded : Icons.check_circle_rounded,
              size: 28.w,
              color: Colors.white,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    saved ? 'Saved!' : 'Complete!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                    ),
                  ),
                  Text(
                    saved
                        ? controller.saveSuccessHint
                        : controller.isAudioResult
                            ? 'Tap Save, then use Share if needed'
                            : controller.isVideoResult
                                ? 'Tap Save to keep the video'
                                : 'Tap Save to keep the result',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildMediaComparisonPreview() {
    return Column(
      children: [
        if (controller.isVideoResult)
          _buildVideoOutputPlayer()
        else if (controller.isAudioResult)
          _buildAudioOutputPlayer()
        else
          Row(
            children: [
              Expanded(
                child: _buildMediaPreviewCard(
                  label: 'Original',
                  path: controller.inputPath,
                  formatLabel: controller.originalFormat,
                  sizeLabel: controller.inputSizeLabel,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildMediaPreviewCard(
                  label: controller.featureTitle,
                  path: controller.outputPath,
                  formatLabel: controller.outputFormat,
                  sizeLabel: controller.outputSizeLabel,
                  highlight: true,
                ),
              ),
            ],
          ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildMediaPreviewCard(
                label: 'Original',
                path: controller.inputPath,
                formatLabel: controller.originalFormat,
                sizeLabel: controller.inputSizeLabel,
                compact: true,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildMediaPreviewCard(
                label: 'Result',
                path: controller.outputPath,
                formatLabel: controller.outputFormat,
                sizeLabel: controller.outputSizeLabel,
                highlight: true,
                compact: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
  Widget _buildVideoOutputPlayer() {
    return Obx(() {
      final isLoading = controller.isMediaPlayerLoading.value;
      final isPlaying = controller.isVideoPlaying.value;
      final isReady = controller.isVideoReady.value;
      return GestureDetector(
        onTap: isLoading ? null : controller.onOutputPreviewTap,
        child: Container(
          height: 180.h,
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(16.w),
            border: Border.all(color: primaryColor.withOpacity(0.35)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.w),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isReady && controller.videoController != null)
                  FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: controller.videoController!.value.size.width,
                      height: controller.videoController!.value.size.height,
                      child: VideoPlayer(controller.videoController!),
                    ),
                  )
                else
                  Center(
                    child: Icon(
                      Icons.videocam_rounded,
                      size: 48.w,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                if (isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.45),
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
                if (!isLoading && !isPlaying)
                  Center(
                    child: Container(
                      width: 52.w,
                      height: 52.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(26.w),
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 28.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                Positioned(
                  top: 10.h,
                  left: 10.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: Text(
                      'Tap to play result',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10.h,
                  left: 10.w,
                  right: 10.w,
                  child: Row(
                    children: [
                      _buildMediaChip(controller.outputSizeLabel),
                      SizedBox(width: 6.w),
                      _buildMediaChip(
                        controller.outputFormat,
                        highlighted: true,
                      ),
                      const Spacer(),
                      _buildMediaChip(controller.outputDurationLabel),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
  Widget _buildAudioOutputPlayer() {
    return Obx(() {
      final isLoading = controller.isMediaPlayerLoading.value;
      final isPlaying = controller.isAudioPlaying.value;
      final progress = controller.audioDurationSec.value > 0
          ? (controller.audioPositionSec.value /
                  controller.audioDurationSec.value)
              .clamp(0.0, 1.0)
          : 0.0;
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16.w),
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: isLoading ? null : controller.onOutputPreviewTap,
              child: Row(
                children: [
                  Container(
                    width: 48.w,
                    height: 48.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(24.w),
                    ),
                    child: isLoading
                        ? Center(
                            child: SizedBox(
                              width: 22.w,
                              height: 22.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : Icon(
                            isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 28.w,
                            color: Colors.white,
                          ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.basename(controller.outputPath),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${controller.outputFormat} · ${controller.outputSizeLabel}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 3.h,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6.w),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 12.w),
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white.withOpacity(0.25),
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: progress,
                onChanged: controller.audioDurationSec.value > 0
                    ? controller.onAudioSeek
                    : null,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.audioProgressLabel,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
                Text(
                  controller.outputBitrateLabel,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
  Widget _buildMediaChip(String label, {bool highlighted = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: highlighted
            ? secondaryContainer
            : Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(6.w),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          color: highlighted ? secondaryColor : Colors.white,
        ),
      ),
    );
  }
  Widget _buildMediaPreviewCard({
    required String label,
    required String path,
    required String formatLabel,
    required String sizeLabel,
    bool highlight = false,
    bool compact = false,
  }) {
    final exists = path.isNotEmpty && File(path).existsSync();
    final isAudio = controller.isAudioPath(path);
    final isVideo = controller.isVideoPath(path);
    return Container(
      height: compact ? 88.h : 140.h,
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFF1C1C1E) : const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(16.w),
        border: Border.all(
          color: highlight ? primaryColor.withOpacity(0.35) : borderColor,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isAudio
                      ? Icons.music_note_rounded
                      : isVideo
                          ? Icons.videocam_rounded
                          : Icons.insert_drive_file_rounded,
                  size: 36.w,
                  color: isAudio
                      ? const Color(0xFF8B5CF6)
                      : Colors.white.withOpacity(0.6),
                ),
                SizedBox(height: 8.h),
                if (exists)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Text(
                      p.basename(path),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.white.withOpacity(0.75),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            top: 8.h,
            left: 8.w,
            right: 8.w,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ),
          Positioned(
            bottom: 8.h,
            left: 8.w,
            right: 8.w,
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(6.w),
                  ),
                  child: Text(
                    sizeLabel,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: secondaryContainer,
                    borderRadius: BorderRadius.circular(6.w),
                  ),
                  child: Text(
                    formatLabel,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                      color: secondaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildResultPreview() {
    return Obx(() {
      final isResult = controller.showResult.value;
      final path = isResult ? controller.outputPath : controller.inputPath;
      final imgW = isResult
          ? controller.imageWidth.value
          : controller.inputImageWidth.value;
      final imgH = isResult
          ? controller.imageHeight.value
          : controller.inputImageHeight.value;
      final aspect = imgW > 0 && imgH > 0 ? imgW / imgH : null;
      final formatLabel = isResult
          ? controller.outputFormat
          : controller.originalFormat;
      if (controller.showCompareSlider) {
        return Column(
          children: [
            CompresslyCompareSlider(
              originalPath: controller.inputPath,
              previewPath: controller.outputPath,
              position: controller.comparePosition.value,
              onPositionChanged: controller.onComparePositionChanged,
              aspectRatio: controller.compareAspectRatio,
              height: 200.h,
            ),
            SizedBox(height: 8.h),
            Text(
              'Drag to compare original and result',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: textSecondary),
            ),
          ],
        );
      }
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final calculatedHeight =
              aspect != null && aspect > 0 ? width / aspect : 200.h;
          final previewHeight = calculatedHeight.clamp(160.h, 240.h);
          return GestureDetector(
            onTap: path.isNotEmpty &&
                    File(path).existsSync() &&
                    controller.isImagePath(path)
                ? () => _showFullPreview(path)
                : null,
            child: SizedBox(
              height: previewHeight,
              width: width,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.w),
                    child: path.isNotEmpty && File(path).existsSync()
                        ? _buildMediaPreview(
                            path: path,
                            width: width,
                            height: previewHeight,
                            formatLabel: formatLabel,
                          )
                        : Container(
                            width: width,
                            height: previewHeight,
                            color: const Color(0xFF3A3A3C),
                            child: Icon(
                              Icons.image_rounded,
                              size: 64.w,
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                  ),
                  Positioned(
                    bottom: 12.h,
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
                      child: Text(
                        imgW > 0 && imgH > 0
                            ? '$imgW × $imgH · $formatLabel'
                            : '${isResult ? controller.featureTitle : 'Original'} · $formatLabel',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (path.isNotEmpty &&
                      File(path).existsSync() &&
                      controller.isImagePath(path))
                    Positioned(
                      top: 12.h,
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.zoom_in_rounded,
                              size: 12.w,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Tap to preview',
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
                ],
              ),
            ),
          );
        },
      );
    });
  }
  Widget _buildPreviewHint({bool isBatch = false}) {
    final text = isBatch
        ? 'Tap any image to preview full size'
        : controller.isAudioResult
            ? 'Play the result above to verify quality'
            : controller.isVideoResult
                ? 'Tap the video to play and verify'
                : controller.canCompareImages
                    ? 'Use Original/Result toggle or drag the compare slider'
                    : 'Tap image to preview full size';
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12.sp, color: textSecondary),
    );
  }
  Widget _buildMediaPreview({
    required String path,
    required double width,
    required double height,
    required String formatLabel,
  }) {
    if (controller.isVideoPath(path)) {
      return Container(
        width: width,
        height: height,
        color: const Color(0xFF0A0A0A),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.videocam_rounded,
              size: 48.w,
              color: Colors.white.withOpacity(0.5),
            ),
            SizedBox(height: 8.h),
            Text(
              formatLabel,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }
    if (controller.isAudioPath(path)) {
      return Container(
        width: width,
        height: height,
        color: const Color(0xFF0A0A0A),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_note_rounded,
              size: 48.w,
              color: Colors.white.withOpacity(0.5),
            ),
            SizedBox(height: 8.h),
            Text(
              formatLabel,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }
    return Image.file(
      File(path),
      width: width,
      height: height,
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      errorBuilder: (_, __, ___) => _buildBrokenImagePreview(width, height),
    );
  }
  Widget _buildBrokenImagePreview(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF3A3A3C),
      child: Icon(
        Icons.broken_image_outlined,
        size: 48.w,
        color: Colors.white.withOpacity(0.4),
      ),
    );
  }
  void _showFullPreview(String path) {
    if (!controller.isImagePath(path)) return;
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(16.w),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.w),
              child: InteractiveViewer(
                child: Image.file(
                  File(path),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => SizedBox(
                    width: 280.w,
                    height: 280.w,
                    child: _buildBrokenImagePreview(280.w, 280.w),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8.h,
              right: 8.w,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.w,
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
  Widget _buildSizeComparisonCard() {
    return Obx(() {
      final showDimensions =
          !controller.isMediaResult && controller.hasResolutionInfo;
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(18.w),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.isResizeResult
                      ? 'Resize Summary'
                      : 'Size Comparison',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: controller.savedLabel == 'No savings'
                        ? const Color(0xFFF3F4F6)
                        : const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(20.w),
                  ),
                  child: Text(
                    controller.savedLabel,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: controller.savedLabel == 'No savings'
                          ? textSecondary
                          : const Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
            if (showDimensions) ...[
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12.w),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Original',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: textSecondary,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            controller.inputResolutionLabel,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16.w,
                      color: textSecondary,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Result',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: textSecondary,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            controller.outputResolutionLabel,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (controller.isMediaResult &&
                controller.inputDurationLabel != '0:00') ...[
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12.w),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Before',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: textSecondary,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '${controller.inputDurationLabel} · ${controller.inputBitrateLabel}',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16.w,
                      color: textSecondary,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'After',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: textSecondary,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '${controller.outputDurationLabel} · ${controller.outputBitrateLabel}',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 16.h),
            _buildSizeBar(
              'Before',
              controller.inputSizeLabel,
              1.0,
              const Color(0xFFE5E5EA),
              textPrimary,
            ),
            SizedBox(height: 12.h),
            _buildSizeBar(
              'After',
              controller.outputSizeLabel,
              controller.sizeRatio,
              primaryColor,
              primaryColor,
            ),
          ],
        ),
      );
    });
  }
  Widget _buildSizeBar(
    String label,
    String size,
    double ratio,
    Color barColor,
    Color valueColor,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12.sp, color: textSecondary),
            ),
            Text(
              size,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.w),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 10.h,
            backgroundColor: bgColor,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
  Widget _buildDetailsCard() {
    return Obx(() {
      final rows = <(String, String, Color, bool)>[
        if (controller.hasTargetSize)
          ('Target Size', controller.targetSizeLabel, primaryColor, false),
        if (controller.isVideoResult) ...[
          ('Original Resolution', controller.inputResolutionLabel, textPrimary, false),
          ('Result Resolution', controller.outputResolutionLabel, primaryColor, false),
          ('Original Duration', controller.inputDurationLabel, textPrimary, false),
          ('Result Duration', controller.outputDurationLabel, primaryColor, false),
          ('Original Bitrate', controller.inputBitrateLabel, textPrimary, false),
          ('Result Bitrate', controller.outputBitrateLabel, primaryColor, false),
        ] else if (controller.isAudioResult) ...[
          ('Original Duration', controller.inputDurationLabel, textPrimary, false),
          ('Result Duration', controller.outputDurationLabel, primaryColor, false),
          ('Original Bitrate', controller.inputBitrateLabel, textPrimary, false),
          ('Result Bitrate', controller.outputBitrateLabel, primaryColor, false),
        ] else if (!controller.isMediaResult) ...[
          ('Original Resolution', controller.inputResolutionLabel, textPrimary, false),
          ('Result Resolution', controller.outputResolutionLabel, primaryColor, false),
        ],
        ('Original Format', controller.originalFormat, textPrimary, true),
        ('Original Size', controller.inputSizeLabel, textPrimary, false),
        ('Result Size', controller.outputSizeLabel, primaryColor, false),
        ('Space Saved', controller.spaceSaved, const Color(0xFF22C55E), false),
        ('Output Format', controller.outputFormat, secondaryColor, true),
      ];
      return Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(18.w),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: List.generate(rows.length, (i) {
            final row = rows[i];
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        row.$1,
                        style: TextStyle(fontSize: 14.sp, color: textSecondary),
                      ),
                      row.$4
                          ? Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: secondaryContainer,
                                borderRadius: BorderRadius.circular(6.w),
                              ),
                              child: Text(
                                row.$2,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: row.$3,
                                ),
                              ),
                            )
                          : Text(
                              row.$2,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: row.$3,
                              ),
                            ),
                    ],
                  ),
                ),
                if (i < rows.length - 1)
                  Divider(height: 1, color: const Color(0xFFF0F0F0)),
              ],
            );
          }),
        ),
      );
    });
  }
  Widget _buildActionButtons({
    String saveLabel = 'Save',
    String shareLabel = 'Share',
  }) {
    return Container(
      color: bgColor,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Obx(() {
                  final saving = controller.isSaving.value;
                  return GestureDetector(
                    onTap: saving ? null : controller.onShare,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16.w),
                        border: Border.all(color: primaryColor, width: 1.5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.share_rounded,
                            size: 18.w,
                            color: primaryColor,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            shareLabel,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Obx(() {
                  final saving = controller.isSaving.value;
                  final saved = controller.isSaved.value;
                  return GestureDetector(
                    onTap: saved ? null : controller.onSave,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      decoration: BoxDecoration(
                        color: saved ? const Color(0xFF22C55E) : primaryColor,
                        borderRadius: BorderRadius.circular(16.w),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (saving)
                            SizedBox(
                              width: 18.w,
                              height: 18.w,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          else
                            Icon(
                              saved ? Icons.check_rounded : Icons.download_rounded,
                              size: 18.w,
                              color: Colors.white,
                            ),
                          SizedBox(width: 6.w),
                          Text(
                            saved
                                ? (saveLabel == 'Save All' ? 'All Saved' : 'Saved')
                                : saveLabel,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          if (controller.showCompressFurther) ...[
            SizedBox(height: 10.h),
            GestureDetector(
              onTap: controller.onCompressFurther,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                decoration: BoxDecoration(
                  color: primaryContainer,
                  borderRadius: BorderRadius.circular(16.w),
                  border: Border.all(color: primaryColor, width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.compress_rounded, size: 18.w, color: primaryColor),
                    SizedBox(width: 6.w),
                    Text(
                      'Compress This Image',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: 10.h),
          GestureDetector(
            onTap: controller.onBackToHomeTap,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16.w),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.home_rounded, size: 18.w, color: textSecondary),
                  SizedBox(width: 6.w),
                  Text(
                    'Back to Home',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: textSecondary,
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
}
