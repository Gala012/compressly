import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import '../../db_compressly/data.dart';
import '../../db_compressly/db_compressly_entity.dart';
import '../../main.dart';
import '../../utils/compressly_media_saver.dart';
import '../../utils/index.dart';
import '../compressly_tab/compressly_tab_logic.dart';
class ResultItem {
  final int id;
  final String feature;
  final String filename;
  final String detail;
  final String outputPath;
  final String? thumbnailPath;
  final DateTime createdAt;
  final bool fileExists;
  final bool isAudio;
  final bool isVideo;
  final Color badgeBg;
  final Color badgeColor;
  const ResultItem({
    required this.id,
    required this.feature,
    required this.filename,
    required this.detail,
    required this.outputPath,
    this.thumbnailPath,
    required this.createdAt,
    required this.fileExists,
    required this.isAudio,
    required this.isVideo,
    required this.badgeBg,
    required this.badgeColor,
  });
}
class ResultGroup {
  final String title;
  final List<ResultItem> items;
  const ResultGroup({required this.title, required this.items});
}
class CompresslyResultsLogic extends GetxController {
  final groups = <ResultGroup>[].obs;
  final isLoading = false.obs;
  final downloadingIds = <int>{}.obs;
  @override
  void onInit() {
    super.onInit();
    loadHistory();
    _listenTabChange();
  }
  void _listenTabChange() {
    if (!Get.isRegistered<CompresslyTabLogic>()) return;
    ever(Get.find<CompresslyTabLogic>().currentIndex, (index) {
      if (index == CompresslyTabLogic.resultsTabIndex) {
        loadHistory();
      }
    });
  }
  Future<void> loadHistory() async {
    try {
      isLoading.value = true;
      final rows = await DbCompressly.instance.getAllHistory();
      final items = <ResultItem>[];
      for (final row in rows) {
        items.add(await _mapEntity(row));
      }
      groups.value = _groupItems(items);
    } catch (_) {
      errorToast('Failed to load results');
    } finally {
      isLoading.value = false;
    }
  }
  Future<ResultItem> _mapEntity(HistoryEntity entity) async {
    final outputPath = entity.outputPath;
    final fileExists = outputPath.isNotEmpty && File(outputPath).existsSync();
    final badge = _badgeForFeature(entity.feature);
    final createdAt = DateTime.tryParse(entity.createdAt) ?? DateTime.now();
    final sizeLabel = fileExists ? await _formatFileSize(outputPath) : null;
    final timeLabel = _formatTime(createdAt);
    final detail = [
      if (sizeLabel != null) sizeLabel,
      timeLabel,
    ].join(' · ');
    return ResultItem(
      id: entity.id!,
      feature: entity.feature,
      filename: p.basename(outputPath.isNotEmpty ? outputPath : entity.inputPath),
      detail: detail,
      outputPath: outputPath,
      thumbnailPath: entity.thumbnailPath,
      createdAt: createdAt,
      fileExists: fileExists,
      isAudio: CompresslyMediaSaver.isAudioPath(outputPath),
      isVideo: CompresslyMediaSaver.isVideoPath(outputPath),
      badgeBg: badge.bg,
      badgeColor: badge.color,
    );
  }
  List<ResultGroup> _groupItems(List<ResultItem> items) {
    if (items.isEmpty) return [];
    final now = DateTime.now();
    final today = <ResultItem>[];
    final yesterday = <ResultItem>[];
    final earlier = <ResultItem>[];
    for (final item in items) {
      if (_isSameDay(item.createdAt, now)) {
        today.add(item);
      } else if (_isSameDay(item.createdAt, now.subtract(const Duration(days: 1)))) {
        yesterday.add(item);
      } else {
        earlier.add(item);
      }
    }
    final result = <ResultGroup>[];
    if (today.isNotEmpty) result.add(ResultGroup(title: 'Today', items: today));
    if (yesterday.isNotEmpty) {
      result.add(ResultGroup(title: 'Yesterday', items: yesterday));
    }
    if (earlier.isNotEmpty) result.add(ResultGroup(title: 'Earlier', items: earlier));
    return result;
  }
  Future<void> onDownload(ResultItem item) async {
    if (!item.fileExists) {
      errorToast('Output file not found');
      return;
    }
    if (downloadingIds.contains(item.id)) return;
    try {
      downloadingIds.add(item.id);
      downloadingIds.refresh();
      final result = await CompresslyMediaSaver.saveToAlbum(
        item.outputPath,
        nameSuffix: item.id,
      );
      if (result.success) {
        if (result.isAudio && result.savedPath != null) {
          successToast(
            CompresslyMediaSaver.saveAudioSuccessMessage(result.savedPath),
          );
          await _showAudioSavedDialog(result.savedPath!);
        } else {
          successToast('Saved to album');
        }
      } else {
        errorToast('Save failed, please check album permissions');
      }
    } catch (e) {
      errorToast('Save failed: $e');
    } finally {
      downloadingIds.remove(item.id);
      downloadingIds.refresh();
    }
  }
  Future<void> deleteItem(ResultItem item) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Result'),
        content: Text(
          'Remove "${item.filename}" from your results? Downloaded files in your album will not be affected.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('Delete', style: TextStyle(color: primaryColor)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await DbCompressly.instance.deleteHistory(item.id);
      await loadHistory();
      successToast('Deleted');
    } catch (_) {
      errorToast('Failed to delete');
    }
  }
  Future<void> onClearAll() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Clear All Results'),
        content: const Text(
          'This will remove all result records. Downloaded files in your album will not be affected.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('Clear', style: TextStyle(color: primaryColor)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await DbCompressly.instance.clearAllHistory();
      groups.clear();
      successToast('All results cleared');
    } catch (_) {
      errorToast('Failed to clear results');
    }
  }
  bool isDownloading(int id) => downloadingIds.contains(id);
  bool get isEmpty => groups.isEmpty;
  Future<void> _showAudioSavedDialog(String savedPath) async {
    final fileName = p.basename(savedPath);
    await Get.dialog<void>(
      AlertDialog(
        title: const Text('Audio Saved'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fileName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              CompresslyMediaSaver.saveAudioLocationHint(savedPath),
              style: const TextStyle(height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              try {
                await SharePlus.instance.share(
                  ShareParams(files: [XFile(savedPath)]),
                );
              } catch (_) {
                errorToast('Share failed');
              }
            },
            child: const Text('Share'),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }
  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  static Future<String> _formatFileSize(String path) async {
    final bytes = await File(path).length();
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
  static String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (_isSameDay(dt, now)) return '${diff.inHours} hr ago';
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (_isSameDay(dt, yesterday)) {
      return 'Yesterday ${_twoDigits(dt.hour)}:${_twoDigits(dt.minute)}';
    }
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day} ${_twoDigits(dt.hour)}:${_twoDigits(dt.minute)}';
  }
  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
  static _BadgeStyle _badgeForFeature(String feature) {
    switch (feature) {
      case 'Smart Compress':
      case 'Max HEIC':
        return const _BadgeStyle(Color(0xFFFEE2E2), Color(0xFFDC2626));
      case 'Video Compress':
        return const _BadgeStyle(Color(0xFFDBEAFE), Color(0xFF1D4ED8));
      case 'Audio Compress':
        return const _BadgeStyle(Color(0xFFF5F3FF), Color(0xFF6D28D9));
      case 'Format Convert':
        return const _BadgeStyle(Color(0xFFEFF6FF), Color(0xFF2563EB));
      case 'Compress to Size':
        return const _BadgeStyle(Color(0xFFF3E8FF), Color(0xFF7C3AED));
      case 'Resize':
        return const _BadgeStyle(Color(0xFFF0FDF4), Color(0xFF16A34A));
      case 'Grid Crop':
        return const _BadgeStyle(Color(0xFFECFDF5), Color(0xFF059669));
      case 'EXIF Remove':
        return const _BadgeStyle(Color(0xFFF3F0FF), Color(0xFF7C3AED));
      default:
        return _BadgeStyle(primaryContainer, primaryColor);
    }
  }
}
class _BadgeStyle {
  final Color bg;
  final Color color;
  const _BadgeStyle(this.bg, this.color);
}
