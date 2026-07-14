import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'compressly_results_logic.dart';
class CompresslyResultsView extends GetView<CompresslyResultsLogic> {
  const CompresslyResultsView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(child: Obx(() => _buildBody())),
        ],
      ),
    );
  }
  Widget _buildAppBar() {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Results',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Processed files history',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Obx(() {
                if (controller.isEmpty) return SizedBox(width: 36.w);
                return GestureDetector(
                  onTap: controller.onClearAll,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: primaryContainer,
                      borderRadius: BorderRadius.circular(20.w),
                    ),
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFFF3B30),
                      ),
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
  Widget _buildBody() {
    if (controller.isLoading.value && controller.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: primaryColor),
      );
    }
    if (controller.isEmpty) {
      return _buildEmptyState();
    }
    return RefreshIndicator(
      color: primaryColor,
      onRefresh: controller.loadHistory,
      child: ListView(
        padding: EdgeInsets.only(top: 20.h, bottom: 16.h),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          for (int i = 0; i < controller.groups.length; i++) ...[
            if (i > 0) SizedBox(height: 20.h),
            _buildGroup(controller.groups[i]),
          ],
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
            Container(
              width: 72.w,
              height: 72.w,
              decoration: BoxDecoration(
                color: primaryContainer,
                borderRadius: BorderRadius.circular(24.w),
              ),
              child: Icon(
                Icons.folder_open_rounded,
                size: 36.w,
                color: primaryColor,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'No results yet',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Processed files will appear here so you can download them again anytime.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildGroup(ResultGroup group) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 2.w),
            child: Row(
              children: [
                Container(
                  width: 3.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                ),
                SizedBox(width: 7.w),
                Text(
                  group.title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16.w),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: List.generate(group.items.length, (i) {
                return Column(
                  children: [
                    _buildResultRow(group.items[i]),
                    if (i < group.items.length - 1)
                      Divider(
                        height: 1,
                        color: const Color(0xFFF0F0F0),
                        indent: 16.w,
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildResultRow(ResultItem item) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Row(
        children: [
          _buildThumbnail(item),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildBadge(item.feature, item.badgeBg, item.badgeColor),
                    if (!item.fileExists) ...[
                      SizedBox(width: 6.w),
                      Text(
                        'File not found',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFFF9500),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  item.filename,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: item.fileExists ? textPrimary : textSecondary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  item.detail,
                  style: TextStyle(fontSize: 12.sp, color: textSecondary),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Obx(() {
            final downloading = controller.isDownloading(item.id);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: item.fileExists && !downloading
                      ? () => controller.onDownload(item)
                      : null,
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: item.fileExists ? primaryContainer : bgColor,
                      borderRadius: BorderRadius.circular(16.w),
                    ),
                    child: downloading
                        ? Padding(
                            padding: EdgeInsets.all(8.w),
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: primaryColor,
                            ),
                          )
                        : Icon(
                            Icons.download_rounded,
                            size: 16.w,
                            color: item.fileExists
                                ? primaryColor
                                : textDisabled,
                          ),
                  ),
                ),
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: () => controller.deleteItem(item),
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: primaryContainer,
                      borderRadius: BorderRadius.circular(16.w),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 16.w,
                      color: const Color(0xFFFF3B30),
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
  Widget _buildThumbnail(ResultItem item) {
    if (item.isAudio) {
      return Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3FF),
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Icon(
          Icons.music_note_rounded,
          size: 24.w,
          color: const Color(0xFF8B5CF6),
        ),
      );
    }
    if (item.isVideo) {
      return Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: secondaryContainer,
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Icon(Icons.videocam_rounded, size: 24.w, color: secondaryColor),
      );
    }
    final thumbPath = item.thumbnailPath ?? item.outputPath;
    if (item.fileExists && thumbPath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12.w),
        child: Image.file(
          File(thumbPath),
          width: 48.w,
          height: 48.w,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildBrokenThumbnail(),
        ),
      );
    }
    return _buildBrokenThumbnail();
  }
  Widget _buildBrokenThumbnail() {
    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: const Color(0xFF3A3A3C).withOpacity(0.4),
        borderRadius: BorderRadius.circular(12.w),
      ),
      child: Icon(
        Icons.broken_image_outlined,
        size: 22.w,
        color: textSecondary,
      ),
    );
  }
  Widget _buildBadge(String label, Color bg, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6.w),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
