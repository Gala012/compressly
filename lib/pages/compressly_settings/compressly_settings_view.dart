import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'compressly_settings_logic.dart';
class CompresslySettingsView extends GetView<CompresslySettingsLogic> {
  const CompresslySettingsView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    title: 'About',
                    items: [
                      _SettingsItem(
                        icon: Icons.shield_rounded,
                        iconColor: const Color(0xFF8B5CF6),
                        iconBg: const Color(0xFFF3E8FF),
                        title: 'Local Processing',
                        subtitle: 'All files are processed on device',
                        showChevron: false,
                      ),
                      _SettingsItem(
                        icon: Icons.info_outline_rounded,
                        iconColor: secondaryColor,
                        iconBg: secondaryContainer,
                        title: 'Version',
                        subtitle: '1.0.0',
                        showChevron: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAppBar() {
    return Container(
      width: double.infinity,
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
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settings',
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800, color: textPrimary, letterSpacing: -0.5),
                ),
                SizedBox(height: 2.h),
                Text(
                  'App preferences & info',
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildSection({required String title, required List<_SettingsItem> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 2.w, bottom: 12.h),
          child: Row(
            children: [
              Container(width: 3.w, height: 14.h, decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(2.w))),
              SizedBox(width: 7.w),
              Text(title, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: textPrimary)),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16.w),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Column(
            children: List.generate(items.length, (i) {
              return Column(
                children: [
                  _buildSettingsRow(items[i]),
                  if (i < items.length - 1) Divider(height: 1, color: const Color(0xFFF0F0F0), indent: 16.w),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
  Widget _buildSettingsRow(_SettingsItem item) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(color: item.iconBg, borderRadius: BorderRadius.circular(12.w)),
            child: Icon(item.icon, size: 18.w, color: item.iconColor),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600, color: textPrimary)),
                if (item.subtitle != null) ...[
                  SizedBox(height: 2.h),
                  Text(item.subtitle!, style: TextStyle(fontSize: 12.sp, color: textSecondary)),
                ],
              ],
            ),
          ),
          if (item.showChevron) Icon(Icons.chevron_right_rounded, size: 18.w, color: textDisabled),
        ],
      ),
    );
  }
}
class _SettingsItem {
  const _SettingsItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    this.subtitle,
    this.showChevron = true,
  });
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String? subtitle;
  final bool showChevron;
}
