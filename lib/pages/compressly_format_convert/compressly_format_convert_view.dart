import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'compressly_format_convert_logic.dart';
class CompresslyFormatConvertView
    extends GetView<CompresslyFormatConvertLogic> {
  const CompresslyFormatConvertView({super.key});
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSelectedFiles(),
                  SizedBox(height: 16.h),
                  _buildSmartRecommendation(),
                  _buildConversionSummary(),
                  SizedBox(height: 20.h),
                  _buildTargetFormat(),
                  SizedBox(height: 20.h),
                  _buildOutputQuality(),
                  SizedBox(height: 16.h),
                  _buildSizeEstimate(),
                  _buildWarningBanner(),
                  _buildFormatDescription(),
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
                  'Format Convert',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: controller.onAddFiles,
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
                      Icon(Icons.add_rounded, size: 13.w, color: primaryColor),
                      SizedBox(width: 4.w),
                      Text(
                        'Add',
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
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildSelectedFiles() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel('Selected Files'),
              if (controller.fileList.isNotEmpty)
                Text(
                  '${controller.fileList.length} image${controller.fileList.length > 1 ? 's' : ''} · Total: ${controller.totalSizeLabel}',
                  style: TextStyle(fontSize: 12.sp, color: textSecondary),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          if (controller.fileList.isEmpty)
            GestureDetector(
              onTap: controller.onAddFiles,
              child: Container(
                width: double.infinity,
                height: 80.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.w),
                  border: Border.all(
                    color: borderColor,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_rounded,
                      size: 28.w,
                      color: textDisabled,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Tap to add images',
                      style: TextStyle(fontSize: 12.sp, color: textDisabled),
                    ),
                  ],
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...List.generate(
                    controller.fileList.length,
                    (i) => Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: _buildThumbItem(i),
                    ),
                  ),
                  _buildAddMoreBtn(),
                ],
              ),
            ),
        ],
      ),
    );
  }
  Widget _buildThumbItem(int index) {
    final item = controller.fileList[index];
    final sizeLabel = item.bytes < 1024 * 1024
        ? '${(item.bytes / 1024).toStringAsFixed(0)} KB'
        : '${(item.bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return SizedBox(
      width: 78.w,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF3A3A3C),
              borderRadius: BorderRadius.circular(10.w),
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(10.w),
                  ),
                  child: SizedBox(
                    height: 64.h,
                    width: 78.w,
                    child: File(item.path).existsSync()
                        ? Image.file(File(item.path), fit: BoxFit.cover)
                        : Container(
                            color: const Color(0xFF4A4A4C),
                            child: Icon(
                              Icons.image_rounded,
                              size: 28.w,
                              color: Colors.white.withOpacity(0.4),
                            ),
                          ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: textPrimary,
                        ),
                      ),
                      Text(
                        sizeLabel,
                        style: TextStyle(fontSize: 11.sp, color: textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 4.h,
            right: 4.w,
            child: GestureDetector(
              onTap: () => controller.onRemoveFile(index),
              child: Container(
                width: 20.w,
                height: 20.w,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(10.w),
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 12.w,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 38.h,
            left: 4.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(4.w),
              ),
              child: Text(
                item.format,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAddMoreBtn() {
    return GestureDetector(
      onTap: controller.onAddFiles,
      child: Container(
        width: 78.w,
        height: 78.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(
            color: borderColor,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Icon(Icons.add_rounded, size: 28.w, color: textDisabled),
      ),
    );
  }
  Widget _buildSmartRecommendation() {
    return Obx(() {
      if (!controller.showRecommendation) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.only(bottom: 12.h),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: const Color(0xFF86EFAC)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 18.w,
                color: const Color(0xFF16A34A),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommended: ${controller.recommendedFormatLabel}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF166534),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      controller.recommendationReason.value,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: controller.onApplyRecommendation,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(8.w),
                  ),
                  child: Text(
                    'Apply',
                    style: TextStyle(
                      fontSize: 12.sp,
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
  Widget _buildConversionSummary() {
    return Obx(() {
      final summary = controller.conversionSummaryLabel;
      if (summary.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.only(bottom: 4.h),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(10.w),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(Icons.swap_horiz_rounded, size: 16.w, color: textSecondary),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  summary,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
  Widget _buildTargetFormat() {
    final formats = [
      {'label': 'HEIC', 'sub': 'Apple'},
      {'label': 'JPEG', 'sub': 'Universal'},
      {'label': 'PNG', 'sub': 'Lossless'},
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Target Format'),
        SizedBox(height: 10.h),
        Obx(
          () => Row(
            children: List.generate(formats.length, (i) {
              final isActive = controller.selectedFormat.value == i;
              final isCurrent = controller.isCurrentFormat(i);
              final isRecommended = controller.recommendedFormat.value == i;
              return Expanded(
                child: GestureDetector(
                  onTap: isCurrent
                      ? null
                      : () => controller.selectedFormat.value = i,
                  child: Container(
                    margin: EdgeInsets.only(
                      right: i < formats.length - 1 ? 6.w : 0,
                    ),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    decoration: BoxDecoration(
                      color: isActive ? primaryContainer : surfaceColor,
                      borderRadius: BorderRadius.circular(12.w),
                      border: Border.all(
                        color: isActive ? primaryColor : borderColor,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          formats[i]['label']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: isCurrent
                                ? textDisabled
                                : (isActive ? primaryColor : textPrimary),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          isCurrent ? 'Current' : formats[i]['sub']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: isActive ? primaryColor : textSecondary,
                          ),
                        ),
                        if (isRecommended && !isCurrent) ...[
                          SizedBox(height: 2.h),
                          Text(
                            'Recommended',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
  Widget _buildOutputQuality() {
    return Obx(() {
      if (!controller.showQualityOptions) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16.w,
                color: textSecondary,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'PNG is lossless. Quality setting does not apply.',
                  style: TextStyle(fontSize: 12.sp, color: textSecondary),
                ),
              ),
            ],
          ),
        );
      }
      final qualities = [
        {'label': 'High Quality', 'sub': '≈90%'},
        {'label': 'Balanced', 'sub': 'Recommended'},
        {'label': 'Small Size', 'sub': '≈60%'},
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('Output Quality'),
          SizedBox(height: 10.h),
          Row(
            children: List.generate(qualities.length, (i) {
              final isActive = controller.selectedQuality.value == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.selectedQuality.value = i,
                  child: Container(
                    margin: EdgeInsets.only(
                      right: i < qualities.length - 1 ? 8.w : 0,
                    ),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    decoration: BoxDecoration(
                      color: isActive ? primaryContainer : surfaceColor,
                      borderRadius: BorderRadius.circular(12.w),
                      border: Border.all(
                        color: isActive ? primaryColor : borderColor,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          qualities[i]['label']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: isActive ? primaryColor : textSecondary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          qualities[i]['sub']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: isActive ? primaryColor : textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      );
    });
  }
  Widget _buildSizeEstimate() {
    return Obx(() {
      if (controller.fileList.isEmpty || controller.isAllSameFormat) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(Icons.analytics_outlined, size: 18.w, color: secondaryColor),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated Output (sample)',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    if (controller.isEstimating.value)
                      Text(
                        'Calculating...',
                        style: TextStyle(fontSize: 11.sp, color: textSecondary),
                      )
                    else if (controller.estimateAvailable.value)
                      Text(
                        '${controller.estimatedSizeLabel} · ${controller.estimatedSavingLabel}',
                        style: TextStyle(fontSize: 11.sp, color: textSecondary),
                      )
                    else
                      Text(
                        'Estimate unavailable',
                        style: TextStyle(fontSize: 11.sp, color: textSecondary),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
  Widget _buildWarningBanner() {
    return Obx(() {
      if (!controller.showTransparentWarning) return const SizedBox.shrink();
      return Container(
        margin: EdgeInsets.only(bottom: 16.h),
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
                'JPEG does not support transparency. Transparent areas will be filled with white.',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF9A3412),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildFormatDescription() {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: secondaryContainer,
          borderRadius: BorderRadius.circular(14.w),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16.w,
                  color: secondaryColor,
                ),
                SizedBox(width: 6.w),
                Text(
                  controller.formatTitle,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: secondaryColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              controller.formatDescription,
              style: TextStyle(
                fontSize: 12.sp,
                color: const Color(0xFF1D4ED8),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildStartButton() {
    return Obx(() {
      final isEmpty = controller.fileList.isEmpty;
      final isSame = controller.isAllSameFormat;
      final isProcessing = controller.isProcessing.value;
      final progress = controller.convertProgress.value;
      final label = isEmpty
          ? 'Add Images First'
          : (isSame
                ? 'Already This Format'
                : (isProcessing
                      ? (progress.isNotEmpty ? progress : 'Converting...')
                      : 'Start Convert'));
      final canTap = !isEmpty && !isSame && !isProcessing;
      return Container(
        color: bgColor,
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        child: GestureDetector(
          onTap: canTap ? controller.onStartConvert : null,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: canTap ? primaryColor : primaryColor.withOpacity(0.4),
              borderRadius: BorderRadius.circular(16.w),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isProcessing)
                  SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                else
                  Icon(Icons.sync_rounded, size: 20.w, color: Colors.white),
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
  Widget _sectionLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}
