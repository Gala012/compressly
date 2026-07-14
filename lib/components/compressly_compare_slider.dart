import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../main.dart';
class CompresslyCompareSlider extends StatelessWidget {
  const CompresslyCompareSlider({
    super.key,
    required this.originalPath,
    required this.previewPath,
    required this.position,
    required this.onPositionChanged,
    this.enabled = true,
    this.height,
    this.aspectRatio,
  });
  final String originalPath;
  final String previewPath;
  final double position;
  final ValueChanged<double> onPositionChanged;
  final bool enabled;
  final double? height;
  final double? aspectRatio;
  @override
  Widget build(BuildContext context) {
    final h = height ?? 260.h;
    final previewExists = previewPath.isNotEmpty && File(previewPath).existsSync();
    final originalExists =
        originalPath.isNotEmpty && File(originalPath).existsSync();
    if (!originalExists) {
      return Container(
        height: h,
        decoration: BoxDecoration(
          color: const Color(0xFF3A3A3C),
          borderRadius: BorderRadius.circular(16.w),
        ),
        child: Icon(
          Icons.image_rounded,
          size: 64.w,
          color: Colors.white.withOpacity(0.3),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final h = _resolveHeight(width);
        return GestureDetector(
          onHorizontalDragUpdate: enabled
              ? (details) {
                  final w = constraints.maxWidth;
                  if (w <= 0) return;
                  final localX = (details.localPosition.dx / w).clamp(0.0, 1.0);
                  onPositionChanged(localX);
                }
              : null,
          onTapDown: enabled
              ? (details) {
                  final w = constraints.maxWidth;
                  if (w <= 0) return;
                  final localX = (details.localPosition.dx / w).clamp(0.0, 1.0);
                  onPositionChanged(localX);
                }
              : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.w),
            child: SizedBox(
              height: h,
              width: width,
              child: Stack(
                children: [
                  SizedBox(
                    width: width,
                    height: h,
                    child: Image.file(
                      File(originalPath),
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  if (previewExists)
                    ClipRect(
                      clipper: _CompareClipper(position),
                      child: SizedBox(
                        width: width,
                        height: h,
                        child: Image.file(
                          File(previewPath),
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                  if (previewExists && enabled)
                    Positioned(
                      left: width * position - 1.w,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 2.w,
                        color: Colors.white,
                      ),
                    ),
                  if (previewExists && enabled)
                    Positioned(
                      left: width * position - 14.w,
                      top: h / 2 - 14.w,
                      child: Container(
                        width: 28.w,
                        height: 28.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.compare_arrows_rounded,
                          size: 16.w,
                          color: textPrimary,
                        ),
                      ),
                    ),
                  Positioned(
                    top: 12.h,
                    left: 12.w,
                    child: _buildLabel('Original'),
                  ),
                  if (previewExists)
                    Positioned(
                      top: 12.h,
                      right: 12.w,
                      child: _buildLabel('Preview'),
                    ),
                  if (!previewExists)
                    Positioned(
                      bottom: 12.h,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(8.w),
                          ),
                          child: Text(
                            'Preview unavailable',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  double _resolveHeight(double width) {
    if (aspectRatio != null && aspectRatio! > 0) {
      return width / aspectRatio!;
    }
    return height ?? 260.h;
  }
  Widget _buildLabel(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(8.w),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
class _CompareClipper extends CustomClipper<Rect> {
  _CompareClipper(this.position);
  final double position;
  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(size.width * position, 0, size.width, size.height);
  }
  @override
  bool shouldReclip(covariant _CompareClipper oldClipper) {
    return oldClipper.position != position;
  }
}
