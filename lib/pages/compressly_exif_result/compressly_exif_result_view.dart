import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'compressly_exif_result_logic.dart';
class CompresslyExifResultView extends GetView<CompresslyExifResultLogic> {
  const CompresslyExifResultView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: Obx(() {
              if (controller.isScanning.value) {
                return _buildScanningState();
              }
              if (controller.isProcessing.value) {
                return _buildProcessingState();
              }
              if (controller.processedFiles.isEmpty) {
                return _buildEmptyState();
              }
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                child: Column(
                  children: [
                    _buildPrivacyScanCard(),
                    SizedBox(height: 16.h),
                    _buildSuccessBanner(),
                    SizedBox(height: 16.h),
                    _buildStatsRow(),
                    SizedBox(height: 16.h),
                    _buildRemovedFieldsCard(),
                    SizedBox(height: 16.h),
                    _buildImageList(),
                    SizedBox(height: 8.h),
                    Text(
                      'Tap image to preview · Use actions to save or share',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.sp, color: textSecondary),
                    ),
                  ],
                ),
              );
            }),
          ),
          Obx(() {
            if (controller.isScanning.value ||
                controller.isProcessing.value ||
                controller.processedFiles.isEmpty) {
              return const SizedBox.shrink();
            }
            return _buildActionButtons();
          }),
        ],
      ),
    );
  }
  Widget _buildScanningState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryColor),
            SizedBox(height: 16.h),
            Text(
              'Scanning EXIF metadata...',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Analyzing privacy risks before processing',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildProcessingState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Obx(
          () => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                child: LinearProgressIndicator(
                  value: controller.processingProgress,
                  minHeight: 6.h,
                  backgroundColor: borderColor,
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(3.w),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Processing ${controller.processingCurrent.value}/${controller.processingTotal.value}',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '${(controller.processingProgress * 100).toStringAsFixed(0)}% · Removing EXIF metadata',
                style: TextStyle(fontSize: 13.sp, color: textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildPrivacyScanCard() {
    return Obx(() {
      final report = controller.scanReport.value;
      if (report == null) return const SizedBox.shrink();
      final before = controller.riskScoreBefore;
      final after = controller.riskScoreAfter;
      final riskColor = before >= 70
          ? const Color(0xFFDC2626)
          : before >= 35
              ? const Color(0xFFF97316)
              : const Color(0xFF16A34A);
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
                Icon(Icons.security_rounded, size: 20.w, color: primaryColor),
                SizedBox(width: 8.w),
                Text(
                  'Privacy Scan Report',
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
                _buildRiskScoreBadge('$before', 'Before', riskColor),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18.w,
                    color: textDisabled,
                  ),
                ),
                _buildRiskScoreBadge(
                  '$after',
                  'After',
                  after == 0
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFF97316),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: riskColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6.w),
                  ),
                  child: Text(
                    report.riskLevelLabel,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: riskColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                if (report.gpsFields.isNotEmpty)
                  _buildCategoryChip(
                    Icons.location_on_rounded,
                    'GPS',
                    '${report.imagesWithGps} img · ${report.gpsFields.length} fields',
                    const Color(0xFFDC2626),
                  ),
                if (report.deviceFields.isNotEmpty)
                  _buildCategoryChip(
                    Icons.phone_android_rounded,
                    'Device',
                    '${report.imagesWithDevice} img · ${report.deviceFields.length} fields',
                    const Color(0xFF8B5CF6),
                  ),
                if (report.timeFields.isNotEmpty)
                  _buildCategoryChip(
                    Icons.access_time_rounded,
                    'Time',
                    '${report.imagesWithTime} img · ${report.timeFields.length} fields',
                    const Color(0xFF2563EB),
                  ),
                if (report.otherFields.isNotEmpty)
                  _buildCategoryChip(
                    Icons.info_outline_rounded,
                    'Other',
                    '${report.otherFields.length} fields',
                    textSecondary,
                  ),
                if (!report.hasMetadata)
                  _buildCategoryChip(
                    Icons.check_circle_outline_rounded,
                    'Clean',
                    'No EXIF metadata detected',
                    const Color(0xFF16A34A),
                  ),
              ],
            ),
            if (controller.recommendedModeLabel.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Text(
                'Recommended: ${controller.recommendedModeLabel}',
                style: TextStyle(fontSize: 12.sp, color: textSecondary),
              ),
            ],
          ],
        ),
      );
    });
  }
  Widget _buildRiskScoreBadge(String score, String label, Color color) {
    return Column(
      children: [
        Text(
          score,
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11.sp, color: textSecondary),
        ),
      ],
    );
  }
  Widget _buildCategoryChip(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10.w),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.w, color: color),
          SizedBox(width: 6.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10.sp, color: textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 56.w,
              color: textDisabled,
            ),
            SizedBox(height: 16.h),
            Text(
              'No files processed',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Obx(
              () => Text(
                controller.hasMode
                    ? 'Select images to remove EXIF metadata using ${controller.modeLabel}.'
                    : 'Choose a privacy mode, then select images to process.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.sp, color: textSecondary),
              ),
            ),
            SizedBox(height: 24.h),
            GestureDetector(
              onTap: controller.onSelectImagesTap,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(14.w),
                ),
                child: Text(
                  'Select Images',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            GestureDetector(
              onTap: controller.onChangeModeTap,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(14.w),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  'Change Mode',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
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
                child: Column(
                  children: [
                    Text(
                      'EXIF Privacy',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    Obx(() {
                      if (!controller.hasMode) return const SizedBox.shrink();
                      return Text(
                        controller.modeLabel,
                        style: TextStyle(fontSize: 12.sp, color: textSecondary),
                      );
                    }),
                  ],
                ),
              ),
              Obx(() {
                if (controller.processedFiles.isEmpty ||
                    controller.isProcessing.value) {
                  return SizedBox(width: 36.w);
                }
                return GestureDetector(
                  onTap: controller.onAddMoreTap,
                  child: Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(18.w),
                    ),
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 20.w,
                      color: primaryColor,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildSuccessBanner() {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16.w),
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(24.w),
              ),
              child: Icon(
                Icons.verified_user_rounded,
                size: 26.w,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Privacy Protected!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                    ),
                  ),
                  Text(
                    '${controller.processedFiles.length} image${controller.processedFiles.length > 1 ? 's' : ''} processed · ${controller.modeLabel}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13.sp,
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
  Widget _buildStatsRow() {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _buildStatCard(
              '${controller.processedFiles.length}',
              'Files',
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildStatCard(
              '${controller.totalRemovedFieldCount}',
              'Fields Removed',
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildStatCard(
              controller.qualityLossLabel,
              'Quality Loss',
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildStatCard(String value, String label) {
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
              fontSize: 22.sp,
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
  Widget _buildRemovedFieldsCard() {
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
                Expanded(
                  child: Text(
                    'Removed Fields',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: controller.onChangeModeTap,
                  child: Text(
                    'Change Mode',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: controller.removedFieldNames
                  .map(
                    (f) => Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: primaryContainer,
                        borderRadius: BorderRadius.circular(6.w),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(height: 12.h),
            Text(
              'Summary of unique removed fields · See each image for details',
              style: TextStyle(fontSize: 12.sp, color: textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildImageList() {
    return Obx(
      () => Column(
        children: List.generate(controller.processedFiles.length, (index) {
          final f = controller.processedFiles[index];
          final isSaved = controller.savedIndices.contains(index);
          final isSaving = controller.savingIndices.contains(index);
          final isExpanded = controller.expandedIndices.contains(index);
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
                  onTap: () => _showFullPreview(index),
                  child: SizedBox(
                    height: 160.h,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        File(f.outputPath).existsSync()
                            ? Image.file(
                                File(f.outputPath),
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: const Color(0xFF3A3A3C),
                                child: Center(
                                  child: Icon(
                                    Icons.image_rounded,
                                    size: 64.w,
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                ),
                              ),
                        if (isSaved)
                          Positioned(
                            top: 8.h,
                            right: 8.w,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF22C55E),
                                borderRadius: BorderRadius.circular(8.w),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 12.w,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    'Saved',
                                    style: TextStyle(
                                      fontSize: 10.sp,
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
                ),
                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.name,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${f.inputSizeLabel} → ${f.outputSizeLabel} · ${f.removedFields.length} field${f.removedFields.length == 1 ? '' : 's'} removed',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: textSecondary,
                        ),
                      ),
                      if (f.removedFields.isNotEmpty) ...[
                        SizedBox(height: 8.h),
                        GestureDetector(
                          onTap: () => controller.toggleFileExpanded(index),
                          child: Row(
                            children: [
                              Icon(
                                isExpanded
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                size: 18.w,
                                color: primaryColor,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                isExpanded
                                    ? 'Hide removed fields'
                                    : 'Show removed fields',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isExpanded) ...[
                          SizedBox(height: 8.h),
                          Wrap(
                            spacing: 6.w,
                            runSpacing: 6.h,
                            children: f.removedFields
                                .map(
                                  (field) => Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: primaryContainer,
                                      borderRadius: BorderRadius.circular(6.w),
                                    ),
                                    child: Text(
                                      field,
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFDC2626),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          _buildFileAction(
                            icon: Icons.share_rounded,
                            label: 'Share',
                            onTap: () => controller.onShareSingle(index),
                          ),
                          SizedBox(width: 8.w),
                          _buildFileAction(
                            icon: Icons.download_rounded,
                            label: isSaved ? 'Saved' : 'Save',
                            onTap: isSaved || isSaving
                                ? null
                                : () => controller.onSaveSingle(index),
                            isLoading: isSaving,
                            isPrimary: !isSaved,
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => controller.onRemoveFile(index),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 20.w,
                              color: textDisabled,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
  Widget _buildFileAction({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    bool isLoading = false,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isPrimary ? primaryContainer : bgColor,
          borderRadius: BorderRadius.circular(10.w),
          border: Border.all(
            color: isPrimary ? primaryColor.withOpacity(0.3) : borderColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              SizedBox(
                width: 14.w,
                height: 14.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primaryColor,
                ),
              )
            else
              Icon(
                icon,
                size: 14.w,
                color: isPrimary ? primaryColor : textSecondary,
              ),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isPrimary ? primaryColor : textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showFullPreview(int index) {
    final path = controller.previewPathAt(index);
    if (path.isEmpty || !File(path).existsSync()) return;
    Get.dialog(
      Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.all(16.w),
        child: GestureDetector(
          onTap: Get.back,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.w),
            child: Image.file(File(path), fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
  Widget _buildActionButtons() {
    return Container(
      color: bgColor,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: controller.onShare,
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
                    Icon(Icons.share_rounded, size: 18.w, color: primaryColor),
                    SizedBox(width: 6.w),
                    Text(
                      'Share All',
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
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Obx(
              () {
                final count = controller.processedFiles.length;
                final saved = controller.savedCount;
                final label = saved >= count
                    ? 'Saved ($count)'
                    : 'Save All ($count)';
                return GestureDetector(
                  onTap: saved >= count ? null : controller.onSaveAll,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    decoration: BoxDecoration(
                      color: saved >= count ? textDisabled : primaryColor,
                      borderRadius: BorderRadius.circular(16.w),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (controller.isSaving.value)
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
                            saved >= count
                                ? Icons.check_rounded
                                : Icons.download_rounded,
                            size: 18.w,
                            color: Colors.white,
                          ),
                        SizedBox(width: 6.w),
                        Text(
                          label,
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
              },
            ),
          ),
        ],
      ),
    );
  }
}
