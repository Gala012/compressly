import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:native_exif/native_exif.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../components/compressly_exif_mode_sheet.dart';
import '../../utils/compressly_exif_scanner.dart';
import '../../utils/compressly_history_helper.dart';
import '../../utils/compressly_media_saver.dart';
import '../../utils/index.dart';
import '../../utils/user_preferences.dart';
class ProcessedFile {
  final String inputPath;
  final String outputPath;
  final String name;
  final int inputBytes;
  final int bytes;
  final List<String> removedFields;
  ProcessedFile({
    required this.inputPath,
    required this.outputPath,
    required this.name,
    required this.inputBytes,
    required this.bytes,
    required this.removedFields,
  });
  String get inputSizeLabel => _formatBytes(inputBytes);
  String get outputSizeLabel => _formatBytes(bytes);
  static String _formatBytes(int value) {
    if (value <= 0) return '-';
    if (value < 1024 * 1024) return '${(value / 1024).toStringAsFixed(1)} KB';
    return '${(value / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
class CompresslyExifResultLogic extends GetxController {
  final isScanning = false.obs;
  final isProcessing = false.obs;
  final isSaving = false.obs;
  final savingIndices = <int>{}.obs;
  final savedIndices = <int>{}.obs;
  final expandedIndices = <int>{}.obs;
  final processingCurrent = 0.obs;
  final processingTotal = 0.obs;
  final selectedMode = ''.obs;
  final processedFiles = <ProcessedFile>[].obs;
  final removedFieldNames = <String>[].obs;
  final scanReport = Rxn<ExifScanReport>();
  final _picker = ImagePicker();
  static const _modeLabels = {
    'gps': 'Remove GPS Location',
    'device': 'Remove Device Info',
    'keep_time': 'Keep Time / Remove Others',
    'all': 'Remove All EXIF',
  };
  String get modeLabel => _modeLabels[selectedMode.value] ?? selectedMode.value;
  bool get hasMode => _modeLabels.containsKey(selectedMode.value);
  double get processingProgress {
    if (processingTotal.value <= 0) return 0;
    return (processingCurrent.value / processingTotal.value).clamp(0.0, 1.0);
  }
  int get riskScoreBefore => scanReport.value?.riskScore ?? 0;
  int get riskScoreAfter =>
      scanReport.value?.riskScoreAfterMode(selectedMode.value) ?? 0;
  String get recommendedModeLabel =>
      _modeLabels[scanReport.value?.recommendedMode ?? ''] ?? '';
  int get totalInputBytes =>
      processedFiles.fold<int>(0, (sum, f) => sum + f.inputBytes);
  int get totalOutputBytes =>
      processedFiles.fold<int>(0, (sum, f) => sum + f.bytes);
  String get qualityLossLabel {
    if (totalInputBytes <= 0) return '0%';
    final delta = totalInputBytes - totalOutputBytes;
    if (delta <= 0) return '0%';
    final pct = (delta / totalInputBytes * 100).clamp(0, 99.99);
    return '${pct.toStringAsFixed(pct >= 10 ? 0 : 1)}%';
  }
  int get savedCount => savedIndices.length;
  int get totalRemovedFieldCount => processedFiles.fold<int>(
        0,
        (sum, f) => sum + f.removedFields.length,
      );
  @override
  void onInit() {
    super.onInit();
    final mode = Get.arguments?['mode'] as String?;
    if (mode != null && _modeLabels.containsKey(mode)) {
      selectedMode.value = mode;
      _saveModePreference(mode);
      _pickAndProcess();
    }
  }
  Future<void> _saveModePreference(String mode) async {
    await UserPreferences.instance.setLastExifMode(mode);
  }
  Future<void> onSelectImagesTap() async {
    if (!hasMode) {
      await onChangeModeTap(startPickAfterSelect: true);
      return;
    }
    await _pickAndProcess();
  }
  Future<void> onAddMoreTap() async {
    if (!hasMode || isProcessing.value || isScanning.value) return;
    await _pickAndProcess(append: true);
  }
  Future<void> onChangeModeTap({bool startPickAfterSelect = false}) async {
    try {
      final mode = await CompresslyExifModeSheet.pick(
        initialMode: hasMode ? selectedMode.value : null,
        recommendedMode: scanReport.value?.recommendedMode,
      );
      if (mode == null || !_modeLabels.containsKey(mode)) return;
      selectedMode.value = mode;
      await _saveModePreference(mode);
      if (startPickAfterSelect) {
        await _pickAndProcess();
      } else if (processedFiles.isEmpty) {
        successToast('Mode updated to $modeLabel');
      } else {
        successToast('Mode updated. New images will use $modeLabel');
      }
    } catch (e) {
      errorToast('Failed to change mode');
    }
  }
  void toggleFileExpanded(int index) {
    if (expandedIndices.contains(index)) {
      expandedIndices.remove(index);
    } else {
      expandedIndices.add(index);
    }
  }
  Future<void> _pickAndProcess({bool append = false}) async {
    if (!hasMode || isProcessing.value || isScanning.value) return;
    try {
      final files = await _picker.pickMultiImage();
      if (files.isEmpty) return;
      final paths = files.map((f) => f.path).toList();
      isScanning.value = true;
      processingCurrent.value = 0;
      processingTotal.value = paths.length;
      ExifScanReport report;
      try {
        report = await CompresslyExifScanner.scanPaths(paths);
      } catch (e) {
        errorToast('Failed to scan EXIF metadata');
        return;
      } finally {
        isScanning.value = false;
      }
      if (!append) {
        scanReport.value = report;
        processedFiles.clear();
        removedFieldNames.clear();
        savedIndices.clear();
        expandedIndices.clear();
      } else {
        scanReport.value = await CompresslyExifScanner.scanPaths([
          ...processedFiles.map((f) => f.inputPath),
          ...paths,
        ]);
      }
      isProcessing.value = true;
      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final newItems = <ProcessedFile>[];
      var failedCount = 0;
      for (int i = 0; i < paths.length; i++) {
        processingCurrent.value = i + 1;
        final src = paths[i];
        try {
          final inputBytes = await File(src).length();
          final outPath =
              '${dir.path}/exif_${ts}_${processedFiles.length + i}${p.extension(src)}';
          final result = await _processExif(src, outPath);
          if (result != null) {
            newItems.add(ProcessedFile(
              inputPath: src,
              outputPath: outPath,
              name: p.basename(src),
              inputBytes: inputBytes,
              bytes: result.bytes,
              removedFields: result.removedFields,
            ));
          } else {
            failedCount++;
          }
        } catch (_) {
          failedCount++;
        }
      }
      if (newItems.isNotEmpty) {
        processedFiles.addAll(newItems);
        _updateRemovedFieldsSummary();
        await _saveHistory(newItems);
      }
      if (failedCount > 0 && newItems.isEmpty) {
        errorToast('Failed to process selected images');
      } else if (failedCount > 0) {
        errorToast(
          '$failedCount image${failedCount > 1 ? 's' : ''} failed to process',
        );
      }
    } catch (e) {
      errorToast('Failed to pick images');
    } finally {
      isScanning.value = false;
      isProcessing.value = false;
      processingCurrent.value = 0;
      processingTotal.value = 0;
    }
  }
  Future<ExifProcessResult?> _processExif(String src, String outPath) async {
    try {
      final attrs = await CompresslyExifScanner.readAttributes(src);
      if (attrs == null || attrs.isEmpty) {
        final result = await FlutterImageCompress.compressAndGetFile(
          src,
          outPath,
          quality: 95,
          keepExif: false,
        );
        if (result == null) return null;
        return ExifProcessResult(
          bytes: await File(result.path).length(),
          removedFields: const ['No EXIF data found'],
        );
      }
      final mode = selectedMode.value;
      final removed = CompresslyExifScanner.computeRemovedFields(attrs, mode);
      final toKeep = <String, Object>{};
      for (final e in attrs.entries) {
        if (!removed.contains(e.key)) toKeep[e.key] = e.value;
      }
      if (mode == 'gps' && removed.isEmpty) {
        errorToast('No GPS data found in this image');
      }
      final tmpOut = '${outPath}_tmp.jpg';
      final compressed = await FlutterImageCompress.compressAndGetFile(
        src,
        tmpOut,
        quality: 95,
        keepExif: false,
      );
      if (compressed == null) return null;
      if (toKeep.isNotEmpty) {
        final outExif = await Exif.fromPath(compressed.path);
        await outExif.writeAttributes(toKeep);
        await outExif.close();
      }
      await File(compressed.path).copy(outPath);
      try {
        await File(compressed.path).delete();
      } catch (_) {}
      return ExifProcessResult(
        bytes: await File(outPath).length(),
        removedFields: removed.isEmpty ? ['No matching fields for mode'] : removed,
      );
    } catch (e) {
      try {
        final result = await FlutterImageCompress.compressAndGetFile(
          src,
          outPath,
          quality: 95,
          keepExif: false,
        );
        if (result == null) return null;
        return ExifProcessResult(
          bytes: await File(result.path).length(),
          removedFields: const ['All EXIF metadata'],
        );
      } catch (_) {
        return null;
      }
    }
  }
  void _updateRemovedFieldsSummary() {
    final merged = <String>{};
    for (final file in processedFiles) {
      merged.addAll(file.removedFields);
    }
    removedFieldNames
      ..clear()
      ..addAll(merged.take(12));
  }
  Future<void> _saveHistory(List<ProcessedFile> items) async {
    if (items.isEmpty) return;
    try {
      await CompresslyHistoryHelper.saveBatch(
        feature: 'EXIF Remove',
        items: items
            .map((f) => (inputPath: f.inputPath, outputPath: f.outputPath))
            .toList(),
      );
    } catch (e) {
      errorToast('Failed to save history');
    }
  }
  Future<void> onSaveAll() async {
    if (isSaving.value || processedFiles.isEmpty) return;
    try {
      isSaving.value = true;
      var saved = 0;
      for (var i = 0; i < processedFiles.length; i++) {
        if (savedIndices.contains(i)) {
          saved++;
          continue;
        }
        final ok = await _saveFileAt(i);
        if (ok) saved++;
      }
      if (saved > 0) {
        successToast('$saved file${saved > 1 ? 's' : ''} saved to album');
      } else {
        errorToast('Save failed, check album permissions');
      }
    } catch (e) {
      errorToast('Save failed: $e');
    } finally {
      isSaving.value = false;
    }
  }
  Future<void> onSaveSingle(int index) async {
    if (index < 0 || index >= processedFiles.length) return;
    if (savingIndices.contains(index) || savedIndices.contains(index)) return;
    try {
      savingIndices.add(index);
      final ok = await _saveFileAt(index);
      if (ok) {
        successToast('Saved to album');
      } else {
        errorToast('Save failed, check album permissions');
      }
    } catch (e) {
      errorToast('Save failed');
    } finally {
      savingIndices.remove(index);
    }
  }
  Future<bool> _saveFileAt(int index) async {
    final file = processedFiles[index];
    final result = await CompresslyMediaSaver.saveToAlbum(
      file.outputPath,
      nameSuffix: DateTime.now().millisecondsSinceEpoch + index,
    );
    if (result.success) {
      savedIndices.add(index);
      return true;
    }
    return false;
  }
  Future<void> onShare() async {
    if (processedFiles.isEmpty) return;
    try {
      final xfiles = processedFiles.map((f) => XFile(f.outputPath)).toList();
      await SharePlus.instance.share(ShareParams(files: xfiles));
    } catch (e) {
      errorToast('Share failed');
    }
  }
  Future<void> onShareSingle(int index) async {
    if (index < 0 || index >= processedFiles.length) return;
    try {
      await SharePlus.instance.share(
        ShareParams(files: [XFile(processedFiles[index].outputPath)]),
      );
    } catch (e) {
      errorToast('Share failed');
    }
  }
  void onRemoveFile(int index) {
    if (index < 0 || index >= processedFiles.length) return;
    try {
      final file = processedFiles.removeAt(index);
      savedIndices.remove(index);
      savingIndices.remove(index);
      expandedIndices.remove(index);
      final updatedSaved = <int>{};
      final updatedExpanded = <int>{};
      for (final i in savedIndices) {
        if (i > index) {
          updatedSaved.add(i - 1);
        } else if (i < index) {
          updatedSaved.add(i);
        }
      }
      for (final i in expandedIndices) {
        if (i > index) {
          updatedExpanded.add(i - 1);
        } else if (i < index) {
          updatedExpanded.add(i);
        }
      }
      savedIndices
        ..clear()
        ..addAll(updatedSaved);
      expandedIndices
        ..clear()
        ..addAll(updatedExpanded);
      try {
        if (File(file.outputPath).existsSync()) {
          File(file.outputPath).deleteSync();
        }
      } catch (_) {}
      if (processedFiles.isEmpty) {
        removedFieldNames.clear();
        scanReport.value = null;
      } else {
        _updateRemovedFieldsSummary();
      }
    } catch (e) {
      errorToast('Failed to remove file');
    }
  }
  String previewPathAt(int index) {
    if (index < 0 || index >= processedFiles.length) return '';
    return processedFiles[index].outputPath;
  }
}
