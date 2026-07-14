import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'compressly_grid_crop_result_logic.dart';
class CompresslyGridCropResultView extends GetView<CompresslyGridCropResultLogic> {
  const CompresslyGridCropResultView({super.key});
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
              child: Column(children: [
                _buildSuccessHint(),
                SizedBox(height: 16.h),
                _buildTileGrid(),
                SizedBox(height: 12.h),
                Text('${controller.count} images · Tap to preview full size',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.sp, color: textSecondary)),
              ]),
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
          child: Row(children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(width: 36.w, height: 36.w,
                decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(18.w)),
                child: Icon(Icons.chevron_left_rounded, size: 22.w, color: textPrimary)),
            ),
            Expanded(child: Column(children: [
              Text('Grid Crop Result', style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: textPrimary)),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.check_circle_rounded, size: 12.w, color: const Color(0xFF22C55E)),
                SizedBox(width: 4.w),
                Text('${controller.count} images ready', style: TextStyle(fontSize: 12.sp, color: const Color(0xFF22C55E))),
              ]),
            ])),
            SizedBox(width: 36.w),
          ]),
        ),
      ),
    );
  }
  Widget _buildSuccessHint() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(16.w)),
      child: Row(children: [
        Icon(Icons.check_circle_rounded, size: 20.w, color: const Color(0xFF22C55E)),
        SizedBox(width: 8.w),
        Expanded(child: Text('Crop complete! Tap any image to preview full size.',
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: const Color(0xFF15803D)))),
      ]),
    );
  }
  Widget _buildTileGrid() {
    final paths = controller.outputPaths;
    if (paths.isEmpty) {
      return Center(child: Text('No output files', style: TextStyle(fontSize: 14.sp, color: textSecondary)));
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, mainAxisSpacing: 8.h, crossAxisSpacing: 8.w,
      ),
      itemCount: paths.length,
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => _showFullPreview(paths[i]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.w),
          child: Stack(children: [
            Positioned.fill(
              child: File(paths[i]).existsSync()
                  ? Image.file(File(paths[i]), fit: BoxFit.cover)
                  : Container(color: const Color(0xFF3A3A3C), child: Center(child: Icon(Icons.image_rounded, size: 32.w, color: Colors.white.withOpacity(0.3)))),
            ),
            Positioned(
              top: 4.h, left: 4.w,
              child: Container(
                width: 20.w, height: 20.w,
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.55), borderRadius: BorderRadius.circular(10.w)),
                child: Center(child: Text('${i + 1}', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.white))),
              ),
            ),
          ]),
        ),
      ),
    );
  }
  void _showFullPreview(String path) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.all(16.w),
        child: GestureDetector(
          onTap: () => Get.back(),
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
      child: Row(children: [
        Expanded(child: GestureDetector(
          onTap: controller.onShare,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(16.w), border: Border.all(color: primaryColor, width: 1.5)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.share_rounded, size: 18.w, color: primaryColor),
              SizedBox(width: 6.w),
              Text('Share', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: primaryColor)),
            ]),
          ),
        )),
        SizedBox(width: 12.w),
        Expanded(child: Obx(() => GestureDetector(
          onTap: controller.onSaveAll,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(16.w)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (controller.isSaving.value)
                SizedBox(width: 18.w, height: 18.w, child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              else
                Icon(Icons.photo_library_rounded, size: 18.w, color: Colors.white),
              SizedBox(width: 6.w),
              Text('Save All (${controller.count})', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            ]),
          ),
        ))),
      ]),
    );
  }
}
