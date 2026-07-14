import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../../utils/compressly_history_helper.dart';
import '../../utils/compressly_media_saver.dart';
import '../../utils/compressly_target_media_compress.dart';
import '../../utils/index.dart';
import '../compressly_tab/compressly_tab_logic.dart';
class BatchResultItem {
  final String inputPath;
  final String outputPath;
  final int inputBytes;
  final int outputBytes;
  final String name;
  BatchResultItem({
    required this.inputPath,
    required this.outputPath,
    required this.inputBytes,
    required this.outputBytes,
    required this.name,
  });
  bool get outputExists =>
      outputPath.isNotEmpty && File(outputPath).existsSync();
  String get inputSizeLabel => _formatBytes(inputBytes);
  String get outputSizeLabel => _formatBytes(outputBytes);
  String get originalFormat => _formatFromPath(inputPath);
  String get outputFormat => _formatFromPath(outputPath);
  String get savedLabel {
    if (inputBytes <= 0) return '0%';
    final saved = inputBytes - outputBytes;
    if (saved <= 0) return 'No savings';
    final pct = (saved / inputBytes * 100).round();
    return 'Saved $pct%';
  }
  static String _formatFromPath(String path) {
    if (path.isEmpty) return '-';
    final ext = p.extension(path).replaceFirst('.', '').toUpperCase();
    return ext.isEmpty ? '-' : ext;
  }
  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
class CompresslyResultLogic extends GetxController {
  final showResult = true.obs;
  final isSaving = false.obs;
  final isSaved = false.obs;
  final isPageLoading = true.obs;
  final dataVersion = 0.obs;
  final targetKb = 0.obs;
  final comparePosition = 0.5.obs;
  final inputImageWidth = 0.obs;
  final inputImageHeight = 0.obs;
  final imageWidth = 0.obs;
  final imageHeight = 0.obs;
  final savedAudioPath = ''.obs;
  final inputDurationSec = 0.0.obs;
  final outputDurationSec = 0.0.obs;
  final inputBitrateKbps = 0.obs;
  final outputBitrateKbps = 0.obs;
  final inputMediaWidth = 0.obs;
  final inputMediaHeight = 0.obs;
  final outputMediaWidth = 0.obs;
  final outputMediaHeight = 0.obs;
  final isVideoReady = false.obs;
  final isVideoPlaying = false.obs;
  final isMediaPlayerLoading = false.obs;
  final isAudioPlaying = false.obs;
  final audioPositionSec = 0.0.obs;
  final audioDurationSec = 0.0.obs;
  late final String feature;
  final batchItems = <BatchResultItem>[];
  VideoPlayerController? _videoController;
  AudioPlayer? _audioPlayer;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    feature = args['feature'] as String? ?? 'Compress';
    final kb = args['targetKb'] as int?;
    if (kb != null && kb > 0) targetKb.value = kb;
    _applyDimensionArgs(args);
    _parseArguments(args);
    _initData();
  }
  @override
  void onClose() {
    _disposeVideoPlayer();
    _disposeAudioPlayer();
    super.onClose();
  }
  void _applyDimensionArgs(Map<String, dynamic> args) {
    final inputW = args['inputWidth'] as int?;
    final inputH = args['inputHeight'] as int?;
    final outputW = args['outputWidth'] as int?;
    final outputH = args['outputHeight'] as int?;
    if (inputW != null && inputW > 0) inputImageWidth.value = inputW;
    if (inputH != null && inputH > 0) inputImageHeight.value = inputH;
    if (outputW != null && outputW > 0) imageWidth.value = outputW;
    if (outputH != null && outputH > 0) imageHeight.value = outputH;
  }
  void _parseArguments(Map<String, dynamic> args) {
    final batch = args['batchResults'] as List<dynamic>?;
    if (batch != null && batch.isNotEmpty) {
      for (final item in batch) {
        final map = item as Map<String, dynamic>;
        final inputPath = map['inputPath'] as String? ?? '';
        final outputPath = map['outputPath'] as String? ?? '';
        batchItems.add(BatchResultItem(
          inputPath: inputPath,
          outputPath: outputPath,
          inputBytes: map['inputBytes'] as int? ?? 0,
          outputBytes: map['outputBytes'] as int? ?? 0,
          name: map['name'] as String? ??
              (inputPath.isNotEmpty ? p.basename(inputPath) : 'Image'),
        ));
      }
      return;
    }
    final inputPath = args['inputPath'] as String? ?? '';
    final outputPath = args['outputPath'] as String? ?? '';
    if (inputPath.isNotEmpty && outputPath.isNotEmpty) {
      batchItems.add(BatchResultItem(
        inputPath: inputPath,
        outputPath: outputPath,
        inputBytes: args['inputBytes'] as int? ?? 0,
        outputBytes: args['outputBytes'] as int? ?? 0,
        name: p.basename(inputPath),
      ));
    }
  }
  VideoPlayerController? get videoController => _videoController;
  String get featureTitle => feature;
  bool get isBatchMode => batchItems.length > 1;
  BatchResultItem? get _primaryItem =>
      batchItems.isNotEmpty ? batchItems.first : null;
  String get inputPath => _primaryItem?.inputPath ?? '';
  String get outputPath => _primaryItem?.outputPath ?? '';
  int get inputBytes => _primaryItem?.inputBytes ?? 0;
  int get outputBytes => _primaryItem?.outputBytes ?? 0;
  bool get outputExists => _primaryItem?.outputExists ?? false;
  bool get hasValidResult => batchItems.any((item) => item.outputExists);
  bool isVideoPath(String path) => CompresslyMediaSaver.isVideoPath(path);
  bool isAudioPath(String path) => CompresslyMediaSaver.isAudioPath(path);
  bool isImagePath(String path) {
    if (path.isEmpty || !File(path).existsSync()) return false;
    return !isVideoPath(path) && !isAudioPath(path);
  }
  bool get isVideoResult => isVideoPath(outputPath);
  bool get isAudioResult => isAudioPath(outputPath);
  bool get isMediaResult => isVideoResult || isAudioResult;
  bool get isCompressToSizeResult => feature == 'Compress to Size';
  bool get hasTargetSize => targetKb.value > 0;
  String get targetSizeLabel {
    if (targetKb.value <= 0) return '-';
    if (targetKb.value < 1024) return '≤ ${targetKb.value} KB';
    final mb = targetKb.value / 1024;
    return mb == mb.roundToDouble()
        ? '≤ ${mb.toInt()} MB'
        : '≤ ${mb.toStringAsFixed(1)} MB';
  }
  bool get canCompareImages =>
      !isBatchMode &&
      !isMediaResult &&
      isImagePath(inputPath) &&
      isImagePath(outputPath);
  bool get showCompareSlider => canCompareImages && showResult.value;
  double? get compareAspectRatio {
    final w = imageWidth.value > 0 ? imageWidth.value : inputImageWidth.value;
    final h = imageHeight.value > 0 ? imageHeight.value : inputImageHeight.value;
    if (w <= 0 || h <= 0) return null;
    return w / h;
  }
  bool get showCompressFurther =>
      feature == 'Resize' &&
      !isBatchMode &&
      isImagePath(outputPath) &&
      hasValidResult;
  bool get isResizeResult => feature == 'Resize';
  bool get isFormatConvertResult => feature == 'Format Convert';
  String get inputResolutionLabel {
    if (isVideoResult || isVideoPath(inputPath)) {
      return inputMediaWidth.value > 0
          ? '${inputMediaWidth.value} × ${inputMediaHeight.value}'
          : '-';
    }
    return inputImageWidth.value > 0
        ? '${inputImageWidth.value} × ${inputImageHeight.value}'
        : '-';
  }
  String get outputResolutionLabel {
    if (isVideoResult) {
      return outputMediaWidth.value > 0
          ? '${outputMediaWidth.value} × ${outputMediaHeight.value}'
          : '-';
    }
    return imageWidth.value > 0 ? '${imageWidth.value} × ${imageHeight.value}' : '-';
  }
  String get resolutionChangeLabel {
    if (inputResolutionLabel == '-' || outputResolutionLabel == '-') return '-';
    return '$inputResolutionLabel → $outputResolutionLabel';
  }
  bool get hasResolutionInfo =>
      inputResolutionLabel != '-' && outputResolutionLabel != '-';
  String get inputDurationLabel => _formatDuration(inputDurationSec.value);
  String get outputDurationLabel => _formatDuration(outputDurationSec.value);
  String get inputBitrateLabel => _formatBitrate(inputBitrateKbps.value);
  String get outputBitrateLabel => _formatBitrate(outputBitrateKbps.value);
  String get audioProgressLabel {
    if (audioDurationSec.value <= 0) return '0:00 / 0:00';
    return '${_formatDuration(audioPositionSec.value)} / ${_formatDuration(audioDurationSec.value)}';
  }
  String get saveSuccessHint {
    if (isVideoResult) return 'Video saved to your photo album';
    if (isAudioResult) {
      return CompresslyMediaSaver.saveAudioSuccessMessage(
        savedAudioPath.value.isEmpty ? null : savedAudioPath.value,
      );
    }
    return 'Image saved to your photo album';
  }
  int get totalInputBytes =>
      batchItems.fold<int>(0, (sum, item) => sum + item.inputBytes);
  int get totalOutputBytes =>
      batchItems.fold<int>(0, (sum, item) => sum + item.outputBytes);
  String get inputSizeLabel => _formatBytes(inputBytes);
  String get outputSizeLabel => _formatBytes(outputBytes);
  String get totalInputSizeLabel => _formatBytes(totalInputBytes);
  String get totalOutputSizeLabel => _formatBytes(totalOutputBytes);
  String get savedLabel {
    if (inputBytes <= 0) return '0%';
    final saved = inputBytes - outputBytes;
    if (saved <= 0) return 'No savings';
    final pct = (saved / inputBytes * 100).round();
    return 'Saved $pct%';
  }
  String get batchSavedLabel {
    if (totalInputBytes <= 0) return '0%';
    final saved = totalInputBytes - totalOutputBytes;
    if (saved <= 0) return 'No savings';
    final pct = (saved / totalInputBytes * 100).round();
    return 'Saved $pct%';
  }
  double get sizeRatio {
    if (inputBytes <= 0) return 0;
    return (outputBytes / inputBytes).clamp(0.05, 1.0);
  }
  double get batchSizeRatio {
    if (totalInputBytes <= 0) return 0;
    return (totalOutputBytes / totalInputBytes).clamp(0.05, 1.0);
  }
  String get spaceSaved {
    final saved = inputBytes - outputBytes;
    if (saved <= 0) return '0 KB';
    final pct = inputBytes > 0 ? (saved / inputBytes * 100).round() : 0;
    return '${_formatBytes(saved)} ($pct%)';
  }
  String get batchSpaceSaved {
    final saved = totalInputBytes - totalOutputBytes;
    if (saved <= 0) return '0 KB';
    final pct =
        totalInputBytes > 0 ? (saved / totalInputBytes * 100).round() : 0;
    return '${_formatBytes(saved)} ($pct%)';
  }
  String get originalFormat => _primaryItem?.originalFormat ?? '-';
  String get outputFormat => _primaryItem?.outputFormat ?? '-';
  String get resolutionLabel => outputResolutionLabel;
  String get previewPath => showResult.value ? outputPath : inputPath;
  String get previewFormatLabel =>
      showResult.value ? outputFormat : originalFormat;
  void onBackTap() => Get.back();
  void onCompressFurther() {
    if (!showCompressFurther) return;
    Get.toNamed('/compress/image', arguments: {
      'path': outputPath,
      'mode': 'smart',
    });
  }
  void onBackToHomeTap() {
    if (Get.isRegistered<CompresslyTabLogic>()) {
      Get.find<CompresslyTabLogic>().currentIndex.value = 0;
    }
    Get.offAllNamed('/tab');
  }
  void onToggleShowResult(bool isResult) {
    showResult.value = isResult;
  }
  void onComparePositionChanged(double value) {
    comparePosition.value = value;
  }
  Future<void> onOutputPreviewTap() async {
    if (isVideoResult) {
      await onToggleVideoPlayback();
      return;
    }
    if (isAudioResult) {
      await onToggleAudioPlayback();
    }
  }
  Future<void> onToggleVideoPlayback() async {
    if (_videoController == null || !isVideoReady.value) {
      final ready = await _initVideoPlayer(outputPath);
      if (!ready) return;
    }
    try {
      if (_videoController!.value.isPlaying) {
        await _videoController!.pause();
      } else {
        await _videoController!.play();
      }
      isVideoPlaying.value = _videoController!.value.isPlaying;
    } catch (_) {
      errorToast('Failed to play video');
    }
  }
  Future<void> onToggleAudioPlayback() async {
    if (_audioPlayer == null) {
      final ready = await _initAudioPlayer(outputPath);
      if (!ready) return;
    }
    try {
      if (isAudioPlaying.value) {
        await _audioPlayer!.pause();
      } else {
        await _audioPlayer!.resume();
      }
    } catch (_) {
      errorToast('Failed to play audio');
    }
  }
  Future<void> onAudioSeek(double value) async {
    if (_audioPlayer == null || audioDurationSec.value <= 0) return;
    try {
      final position = Duration(
        milliseconds: (value * audioDurationSec.value * 1000).round(),
      );
      await _audioPlayer!.seek(position);
      audioPositionSec.value = value * audioDurationSec.value;
    } catch (_) {}
  }
  Future<void> _initData() async {
    isPageLoading.value = true;
    try {
      await _resolveFileSizes();
      dataVersion.value++;
      if (!isBatchMode) {
        await _loadImageDimensions();
        if (isMediaResult) {
          await _loadMediaProbes();
          await _initOutputPlayer();
        }
      }
      await _saveHistory();
    } finally {
      isPageLoading.value = false;
    }
  }
  Future<void> _resolveFileSizes() async {
    for (int i = 0; i < batchItems.length; i++) {
      final item = batchItems[i];
      try {
        var inputBytes = item.inputBytes;
        var outputBytes = item.outputBytes;
        if (inputBytes <= 0 && item.inputPath.isNotEmpty) {
          final file = File(item.inputPath);
          if (file.existsSync()) {
            inputBytes = await file.length();
          }
        }
        if (outputBytes <= 0 && item.outputPath.isNotEmpty) {
          final file = File(item.outputPath);
          if (file.existsSync()) {
            outputBytes = await file.length();
          }
        }
        if (inputBytes != item.inputBytes || outputBytes != item.outputBytes) {
          batchItems[i] = BatchResultItem(
            inputPath: item.inputPath,
            outputPath: item.outputPath,
            inputBytes: inputBytes,
            outputBytes: outputBytes,
            name: item.name,
          );
        }
      } catch (_) {}
    }
  }
  Future<void> _loadImageDimensions() async {
    if (!isImagePath(inputPath) && !isImagePath(outputPath)) return;
    await _loadDimensionsForPath(
      inputPath,
      inputImageWidth,
      inputImageHeight,
    );
    await _loadDimensionsForPath(outputPath, imageWidth, imageHeight);
  }
  Future<void> _loadMediaProbes() async {
    if (inputPath.isNotEmpty && File(inputPath).existsSync()) {
      final probe = await CompresslyTargetMediaCompress.probe(inputPath);
      if (probe != null) _applyProbe(probe, isInput: true);
    }
    if (outputPath.isNotEmpty && File(outputPath).existsSync()) {
      final probe = await CompresslyTargetMediaCompress.probe(outputPath);
      if (probe != null) _applyProbe(probe, isInput: false);
    }
  }
  void _applyProbe(MediaProbeInfo probe, {required bool isInput}) {
    if (isInput) {
      inputDurationSec.value = probe.durationSec;
      inputBitrateKbps.value = isVideoResult
          ? probe.totalBitrateKbps
          : probe.audioBitrateKbps;
      inputMediaWidth.value = probe.width;
      inputMediaHeight.value = probe.height;
      return;
    }
    outputDurationSec.value = probe.durationSec;
    outputBitrateKbps.value = isVideoResult
        ? probe.totalBitrateKbps
        : probe.audioBitrateKbps;
    outputMediaWidth.value = probe.width;
    outputMediaHeight.value = probe.height;
    if (isAudioResult && audioDurationSec.value <= 0) {
      audioDurationSec.value = probe.durationSec;
    }
  }
  Future<void> _initOutputPlayer() async {
    if (isVideoResult) {
      await _initVideoPlayer(outputPath);
    } else if (isAudioResult) {
      await _initAudioPlayer(outputPath);
    }
  }
  Future<bool> _initVideoPlayer(String path) async {
    if (path.isEmpty || !File(path).existsSync()) return false;
    await _disposeVideoPlayer();
    isMediaPlayerLoading.value = true;
    try {
      final controller = VideoPlayerController.file(File(path));
      _videoController = controller;
      controller.addListener(_onVideoUpdate);
      await controller.initialize();
      isVideoReady.value = true;
      isVideoPlaying.value = false;
      return true;
    } catch (_) {
      await _disposeVideoPlayer();
      return false;
    } finally {
      isMediaPlayerLoading.value = false;
    }
  }
  Future<bool> _initAudioPlayer(String path) async {
    if (path.isEmpty || !File(path).existsSync()) return false;
    await _disposeAudioPlayer();
    isMediaPlayerLoading.value = true;
    try {
      final player = AudioPlayer();
      _audioPlayer = player;
      player.onPlayerStateChanged.listen((state) {
        isAudioPlaying.value = state == PlayerState.playing;
      });
      player.onDurationChanged.listen((duration) {
        if (duration.inMilliseconds > 0) {
          audioDurationSec.value = duration.inMilliseconds / 1000;
        }
      });
      player.onPositionChanged.listen((position) {
        audioPositionSec.value = position.inMilliseconds / 1000;
      });
      await player.setSourceDeviceFile(path);
      isAudioPlaying.value = false;
      return true;
    } catch (_) {
      await _disposeAudioPlayer();
      return false;
    } finally {
      isMediaPlayerLoading.value = false;
    }
  }
  void _onVideoUpdate() {
    final playing = _videoController?.value.isPlaying ?? false;
    if (isVideoPlaying.value != playing) {
      isVideoPlaying.value = playing;
    }
  }
  Future<void> _disposeVideoPlayer() async {
    _videoController?.removeListener(_onVideoUpdate);
    await _videoController?.dispose();
    _videoController = null;
    isVideoReady.value = false;
    isVideoPlaying.value = false;
  }
  Future<void> _disposeAudioPlayer() async {
    await _audioPlayer?.stop();
    await _audioPlayer?.dispose();
    _audioPlayer = null;
    isAudioPlaying.value = false;
    audioPositionSec.value = 0;
    audioDurationSec.value = 0;
  }
  Future<void> _loadDimensionsForPath(
    String path,
    RxInt width,
    RxInt height,
  ) async {
    if (path.isEmpty) return;
    try {
      final file = File(path);
      if (!file.existsSync()) return;
      final bytes = await file.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded != null) {
        final oriented = img.bakeOrientation(decoded);
        width.value = oriented.width;
        height.value = oriented.height;
      }
    } catch (_) {}
  }
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
  String _formatDuration(double seconds) {
    if (seconds <= 0) return '0:00';
    final total = seconds.round();
    final minutes = total ~/ 60;
    final secs = total % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
  String _formatBitrate(int kbps) {
    if (kbps <= 0) return '-';
    if (kbps >= 1000) return '${(kbps / 1000).toStringAsFixed(1)} Mbps';
    return '$kbps kbps';
  }
  Future<void> _saveHistory() async {
    try {
      if (!hasValidResult) return;
      await CompresslyHistoryHelper.saveBatch(
        feature: feature,
        items: batchItems
            .where((item) => item.outputExists)
            .map((item) => (inputPath: item.inputPath, outputPath: item.outputPath))
            .toList(),
      );
    } catch (e) {
      errorToast('Failed to save history record');
    }
  }
  Future<void> onSave() async {
    if (isSaving.value || isSaved.value) return;
    if (!hasValidResult) {
      errorToast('Output file not found');
      return;
    }
    if (isBatchMode) {
      await _saveAll();
      return;
    }
    try {
      isSaving.value = true;
      final result = await CompresslyMediaSaver.saveToAlbum(outputPath);
      if (result.success) {
        isSaved.value = true;
        if (result.isAudio && result.savedPath != null) {
          savedAudioPath.value = result.savedPath!;
          successToast(
            CompresslyMediaSaver.saveAudioSuccessMessage(result.savedPath),
          );
          await _showAudioSavedDialog(result.savedPath!);
        } else {
          successToast(_saveSuccessMessage());
        }
      } else {
        errorToast(_saveFailedMessage());
      }
    } catch (e) {
      errorToast('Save failed: $e');
    } finally {
      isSaving.value = false;
    }
  }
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
              await onShareSavedAudio(savedPath);
            },
            child: const Text('Share'),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }
  Future<void> onShareSavedAudio(String path) async {
    if (path.isEmpty || !File(path).existsSync()) {
      errorToast('Saved file not found');
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(files: [XFile(path)]),
      );
    } catch (e) {
      errorToast('Share failed');
    }
  }
  Future<void> _saveAll() async {
    try {
      isSaving.value = true;
      var saved = 0;
      for (final item in batchItems) {
        if (!item.outputExists) continue;
        try {
          final result = await CompresslyMediaSaver.saveToAlbum(
            item.outputPath,
            nameSuffix: saved,
          );
          if (result.success) saved++;
        } catch (_) {}
      }
      if (saved > 0) {
        isSaved.value = true;
        successToast('$saved file${saved > 1 ? 's' : ''} saved');
      } else {
        errorToast(_saveFailedMessage());
      }
    } catch (e) {
      errorToast('Save failed: $e');
    } finally {
      isSaving.value = false;
    }
  }
  String _saveSuccessMessage() {
    if (isAudioResult) {
      return CompresslyMediaSaver.saveAudioSuccessMessage(
        savedAudioPath.value.isEmpty ? null : savedAudioPath.value,
      );
    }
    if (isVideoResult) return 'Video saved to your photo album';
    return 'Image saved to your photo album';
  }
  String _saveFailedMessage() {
    if (isAudioResult) return 'Save failed, please check storage permissions';
    return 'Save failed, please check album permissions';
  }
  bool get canPreview {
    final path = previewPath;
    return path.isNotEmpty && File(path).existsSync();
  }
  Future<void> onShare() async {
    if (isSaving.value) return;
    if (!hasValidResult) {
      errorToast('Output file not found');
      return;
    }
    try {
      final files = batchItems
          .where((item) => item.outputExists)
          .map((item) => XFile(item.outputPath))
          .toList();
      if (files.isEmpty) {
        errorToast('Output file not found');
        return;
      }
      await SharePlus.instance.share(ShareParams(files: files));
    } catch (e) {
      errorToast('Share failed');
    }
  }
}
