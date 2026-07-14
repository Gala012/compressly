import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../compressly_home/compressly_home_view.dart';
import '../compressly_settings/compressly_settings_view.dart';
import '../compressly_results/compressly_results_view.dart';
import 'compressly_tab_logic.dart';
class CompresslyTabView extends GetView<CompresslyTabLogic> {
  const CompresslyTabView({super.key});
  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: IndexedStack(
            index: controller.currentIndex.value,
            children: const [
              CompresslyHomeView(),
              CompresslyResultsView(),
              CompresslySettingsView(),
            ],
          ),
          bottomNavigationBar: _buildTabBar(),
        ));
  }
  Widget _buildTabBar() {
    return Obx(() => Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            border: Border(top: BorderSide(color: borderColor.withOpacity(0.6), width: 0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 14.h),
          child: Row(
            children: [
              _buildTabItem(0, Icons.house_rounded, Icons.house_outlined, 'Home'),
              _buildTabItem(1, Icons.folder_special_rounded, Icons.folder_special_outlined, 'Results'),
              _buildTabItem(2, Icons.settings_rounded, Icons.settings_outlined, 'Settings'),
            ],
          ),
        ));
  }
  Widget _buildTabItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = controller.currentIndex.value == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.onTabTap(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isActive ? primaryColor.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(16.w),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  isActive ? activeIcon : inactiveIcon,
                  key: ValueKey(isActive),
                  size: 24.w,
                  color: isActive ? primaryColor : iconInactive,
                ),
              ),
              SizedBox(height: 5.h),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? primaryColor : iconInactive,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
