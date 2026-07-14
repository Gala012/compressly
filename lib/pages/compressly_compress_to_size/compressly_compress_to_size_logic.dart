import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import '../../components/compressly_audio_pick_sheet.dart';
import '../../components/compressly_media_type_sheet.dart';
import '../../utils/compressly_target_media_compress.dart';
import '../../utils/compressly_target_image_compress.dart';
import '../../utils/compressly_target_size_helper.dart';
import '../../utils/index.dart';
import '../../utils/user_preferences.dart';
class CompresslyCompressToSizeLogic extends GetxController {
  final selectedMediaType = 'image'.obs;
  final filePath = ''.obs;
  final fileBytes = 0.obs;
  final fileName = ''.obs;
  final targetKb = 0.obs;
  final customSizeText = ''.obs;
  final customSizeUnit = 'MB'.obs;
  final isCustomTarget = false.obs;
  final alreadyMeetsTarget = false.obs;
  final isProcessing = false.obs;
  final selectedScenarioId = ''.obs;
  final recentTargets = <int>[].obs;
  final suggestedTargetKb = 0.obs;
  final feasibilityStatus = FeasibilityStatus.none.obs;
  final feasibilityProgress = 0.0.obs;
  final feasibilityHint = ''.obs;
  final minAchievableKb = 0.obs;
  final imageWidth = 0.obs;
  final imageHeight = 0.obs;
  final imageFormat = ''.obs;
  final hasAlpha = false.obs;
  final recommendedStrategy = '-'.obs;
  final isVideoReady = false.obs;
  final isVideoPlaying = false.obs;
  final isAudioPlaying = false.obs;
  final isMediaLoading = false.obs;
  final _picker = ImagePicker();
  CompresslyTargetImageCompress? _compressor;
  MediaProbeInfo? _mediaProbe;
  VideoPlayerController? _videoController;
  AudioPlayer? _audioPlayer;
  static const _imageSizes = [200, 500, 2048];
  static const _videoSizes = [10240, 25600, 51200, 102400];
  static const _audioSizes = [5120, 10240, 20480, 51200];
  static const _supportedImageExts = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
    'heif',
  };
  static const _supportedVideoExts = {'mp4', 'mov', 'm4v'};
  bool get isImage => selectedMediaType.value == 'image';
  bool get isVideo => selectedMediaType.value == 'video';
  bool get isAudio => selectedMediaType.value == 'audio';
  List<int> get presetSizes {
    switch (selectedMediaType.value) {
      case 'video':
        return _videoSizes;
      case 'audio':
        return _audioSizes;
      default:
        return _imageSizes;
    }
  }
  List<TargetScenario> get scenarios =>
      CompresslyTargetSizeHelper.scenariosFor(selectedMediaType.value);
  bool get showFeasibilityMeter =>
      fileBytes.value > 0 && targetKb.value > 0;
  bool get showSuggestion =>
      fileBytes.value > 0 &&
      suggestedTargetKb.value > 0 &&
      suggestedTargetKb.value != targetKb.value;
  String get mediaTypeLabel {
    switch (selectedMediaType.value) {
      case 'video':
        return 'Video';
      case 'audio':
        return 'Audio';
      default:
        return 'Image';
    }
  }
  String formatSize(int kb) => CompresslyTargetSizeHelper.formatKbLabel(kb);
  String get originalSizeLabel {
    if (fileBytes.value == 0) return '-';
    return _formatBytes(fileBytes.value);
  }
  String get targetSizeLabel {
    if (targetKb.value == 0) return '-';
    return formatSize(targetKb.value);
  }
  String get suggestedTargetLabel {
    if (suggestedTargetKb.value == 0) return '-';
    return formatSize(suggestedTargetKb.value);
  }
  String get estimatedOutput {
    if (targetKb.value == 0) return '-';
    final kb = targetKb.value;
    if (kb < 1024) return '~$kb KB';
    return '~${(kb / 1024).toStringAsFixed(1)} MB';
  }
  String get emptyStateHint {
    if (isVideo) return 'Tap to select a video';
    if (isAudio) return 'Tap to browse audio files';
    return 'Tap to select an image';
  }
  String get switchFileLabel {
    if (isVideo) return 'Switch Video';
    if (isAudio) return 'Switch Audio';
    return 'Switch Image';
  }
  VideoPlayerController? get videoController => _videoController;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      selectedMediaType.value = args['mediaType'] as String? ?? 'image';
    }
    _loadRecentTargets();
  }
  @override
  void onReady() {
    super.onReady();
    if (filePath.value.isEmpty) {
      onPickFile();
    }
  }
  void onBackTap() => Get.back();
  @override
  void onClose() {
    _disposeMediaPlayers();
    super.onClose();
  }
  Future<void> onPreviewTap() async {
    if (isMediaLoading.value) return;
    if (filePath.value.isEmpty) {
      await onPickFile();
      return;
    }
    if (isVideo) {
      await onToggleVideoPlayback();
    } else if (isAudio) {
      await onToggleAudioPlayback();
    }
  }
  Future<void> onToggleVideoPlayback() async {
    if (filePath.value.isEmpty) return;
    if (!isVideoReady.value) {
      final ready = await _initVideoPlayer(filePath.value);
      if (!ready) return;
    }
    if (_videoController == null) return;
    try {
      if (_videoController!.value.isPlaying) {
        await _videoController!.pause();
      } else {
        await _videoController!.play();
      }
      isVideoPlaying.value = _videoController!.value.isPlaying;
    } catch (e) {
      errorToast('Failed to play video');
    }
  }
  Future<void> onToggleAudioPlayback() async {
    if (filePath.value.isEmpty) return;
    if (_audioPlayer == null) {
      final ready = await _initAudioPlayer(filePath.value);
      if (!ready) return;
    }
    try {
      if (isAudioPlaying.value) {
        await _audioPlayer!.pause();
      } else {
        await _audioPlayer!.play(DeviceFileSource(filePath.value));
      }
    } catch (e) {
      errorToast('Failed to play audio');
    }
  }
  void _onVideoUpdate() {
    final playing = _videoController?.value.isPlaying ?? false;
    if (isVideoPlaying.value != playing) {
      isVideoPlaying.value = playing;
    }
  }
  Future<void> _disposeMediaPlayers() async {
    _videoController?.removeListener(_onVideoUpdate);
    await _videoController?.dispose();
    _videoController = null;
    isVideoReady.value = false;
    isVideoPlaying.value = false;
    isMediaLoading.value = false;
    await _audioPlayer?.stop();
    await _audioPlayer?.dispose();
    _audioPlayer = null;
    isAudioPlaying.value = false;
  }
  Future<bool> _initVideoPlayer(String path) async {
    if (_videoController != null && isVideoReady.value) return true;
    await _disposeMediaPlayers();
    isMediaLoading.value = true;
    try {
      final controller = VideoPlayerController.file(File(path));
      _videoController = controller;
      controller.addListener(_onVideoUpdate);
      await controller.initialize();
      isVideoReady.value = true;
      isVideoPlaying.value = false;
      return true;
    } catch (e) {
      await _disposeMediaPlayers();
      errorToast('Failed to load video');
      return false;
    } finally {
      isMediaLoading.value = false;
    }
  }
  Future<bool> _initAudioPlayer(String path) async {
    if (_audioPlayer != null) return true;
    isMediaLoading.value = true;
    try {
      final player = AudioPlayer();
      _audioPlayer = player;
      player.onPlayerStateChanged.listen((state) {
        isAudioPlaying.value = state == PlayerState.playing;
      });
      await player.setSourceDeviceFile(path);
      isAudioPlaying.value = false;
      return true;
    } catch (e) {
      await _audioPlayer?.dispose();
      _audioPlayer = null;
      isAudioPlaying.value = false;
      errorToast('Failed to load audio');
      return false;
    } finally {
      isMediaLoading.value = false;
    }
  }
  Future<void> _loadRecentTargets() async {
    recentTargets.value = await UserPreferences.instance.getRecentTargets(
      selectedMediaType.value,
    );
  }
  Future<void> _saveRecentTarget() async {
    if (targetKb.value <= 0) return;
    await UserPreferences.instance.addRecentTarget(
      selectedMediaType.value,
      targetKb.value,
    );
    await _loadRecentTargets();
  }
  Future<void> onChangeMediaTypeTap() async {
    final type = await CompresslyMediaTypeSheet.pick();
    if (type == null || type == selectedMediaType.value) return;
    selectedMediaType.value = type;
    filePath.value = '';
    fileName.value = '';
    fileBytes.value = 0;
    targetKb.value = 0;
    customSizeText.value = '';
    isCustomTarget.value = false;
    alreadyMeetsTarget.value = false;
    selectedScenarioId.value = '';
    suggestedTargetKb.value = 0;
    imageWidth.value = 0;
    imageHeight.value = 0;
    imageFormat.value = '';
    hasAlpha.value = false;
    recommendedStrategy.value = '-';
    _compressor = null;
    _mediaProbe = null;
    await _disposeMediaPlayers();
    _resetFeasibility();
    await _loadRecentTargets();
    await onPickFile();
  }
  void _resetFeasibility() {
    feasibilityStatus.value = FeasibilityStatus.none;
    feasibilityProgress.value = 0;
    feasibilityHint.value = '';
    minAchievableKb.value = 0;
  }
  void onScenarioTap(TargetScenario scenario) {
    targetKb.value = scenario.targetKb;
    selectedScenarioId.value = scenario.id;
    isCustomTarget.value = false;
    customSizeText.value = '';
    _validateTarget();
    _saveRecentTarget();
  }
  void onTargetSizeTap(int kb) {
    targetKb.value = kb;
    selectedScenarioId.value = '';
    isCustomTarget.value = false;
    customSizeText.value = '';
    _validateTarget();
    _saveRecentTarget();
  }
  void onRecentTargetTap(int kb) => onTargetSizeTap(kb);
  void onApplySuggestion() {
    if (suggestedTargetKb.value <= 0) return;
    onTargetSizeTap(suggestedTargetKb.value);
  }
  void toggleCustomSizeUnit() {
    customSizeUnit.value = customSizeUnit.value == 'KB' ? 'MB' : 'KB';
  }
  void onCustomSizeChanged(String value) {
    customSizeText.value = value;
  }
  void onCustomSizeConfirm() {
    final text = customSizeText.value.trim();
    if (text.isEmpty) {
      errorToast('Please enter a valid size');
      return;
    }
    final val = double.tryParse(text);
    if (val == null || val <= 0) {
      errorToast('Please enter a valid size');
      return;
    }
    targetKb.value =
        customSizeUnit.value == 'MB' ? (val * 1024).round() : val.round();
    selectedScenarioId.value = '';
    isCustomTarget.value = true;
    _validateTarget();
    _saveRecentTarget();
  }
  Future<void> onPickFile() async {
    try {
      if (isAudio) {
        await _pickAudioFile();
        return;
      }
      if (isVideo) {
        await _pickVideoFile();
        return;
      }
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;
      final ext = p.extension(file.path).replaceFirst('.', '').toLowerCase();
      if (!_supportedImageExts.contains(ext)) {
        errorToast('Unsupported format. Supported: JPEG, PNG, HEIC, WebP');
        return;
      }
      await _applyPickedFile(file.path, ext);
    } catch (e) {
      errorToast('Failed to pick file');
    }
  }
  Future<void> _pickVideoFile() async {
    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file == null) return;
      final path = file.path;
      if (path.isEmpty) {
        errorToast('Failed to pick file');
        return;
      }
      final ext = p.extension(path).replaceFirst('.', '').toLowerCase();
      if (!_supportedVideoExts.contains(ext)) {
        errorToast('Unsupported format. Supported: MP4, MOV');
        return;
      }
      await _applyPickedFile(path, ext);
    } catch (e) {
      errorToast('Failed to pick file');
    }
  }
  Future<void> _pickAudioFile() async {
    try {
      isMediaLoading.value = true;
      final path = await CompresslyAudioPickSheet.pick();
      isMediaLoading.value = false;
      if (path == null || path.isEmpty) return;
      final ext = CompresslyAudioPickSheet.extensionFrom(
        path,
        p.basename(path),
      );
      if (!CompresslyAudioPickSheet.isSupportedExtension(ext)) {
        errorToast('Unsupported format. Supported: MP3, AAC, M4A, WAV');
        return;
      }
      await _applyPickedFile(path, ext.isEmpty ? 'm4a' : ext);
    } catch (e) {
      isMediaLoading.value = false;
      errorToast('Failed to pick file');
    }
  }
  Future<void> _applyPickedFile(String path, String ext) async {
    await _disposeMediaPlayers();
    _mediaProbe = null;
    filePath.value = path;
    fileName.value = p.basename(path);
    try {
      fileBytes.value = await File(path).length();
    } catch (_) {
      errorToast('Failed to read selected file');
      return;
    }
    if (isImage) {
      await _loadImageMeta();
    } else {
      _compressor = null;
      imageWidth.value = 0;
      imageHeight.value = 0;
      imageFormat.value = ext.toUpperCase();
      hasAlpha.value = false;
      recommendedStrategy.value = 'Analyzing file...';
      if (isVideo) {
        imageWidth.value = 0;
        imageHeight.value = 0;
      }
      _probeMedia(path);
    }
    _validateTarget();
  }
  Future<void> _probeMedia(String path) async {
    try {
      final probe = await CompresslyTargetMediaCompress.probe(path);
      _mediaProbe = probe;
      if (probe != null && isVideo) {
        imageWidth.value = probe.width;
        imageHeight.value = probe.height;
      }
      _updateRecommendedStrategy();
      _refreshTargetInsights();
    } catch (_) {
      recommendedStrategy.value = '-';
    }
  }
  Future<void> _loadImageMeta() async {
    try {
      _compressor = await CompresslyTargetImageCompress.fromPath(filePath.value);
      if (_compressor == null) {
        errorToast('Failed to load image info');
        return;
      }
      imageWidth.value = _compressor!.imageWidth;
      imageHeight.value = _compressor!.imageHeight;
      imageFormat.value = _compressor!.imageFormat;
      hasAlpha.value = _compressor!.hasAlpha;
      _updateRecommendedStrategy();
    } catch (e) {
      errorToast('Failed to load image info');
    }
  }
  void _validateTarget() {
    if (fileBytes.value > 0 &&
        targetKb.value > 0 &&
        fileBytes.value <= targetKb.value * 1024) {
      alreadyMeetsTarget.value = true;
      errorToast('File already meets the target size!');
    } else {
      alreadyMeetsTarget.value = false;
    }
    _updateRecommendedStrategy();
    _refreshTargetInsights();
  }
  void _refreshTargetInsights() {
    if (fileBytes.value <= 0) {
      suggestedTargetKb.value = 0;
      _resetFeasibility();
      return;
    }
    suggestedTargetKb.value = CompresslyTargetSizeHelper.suggestTargetKb(
      fileBytes: fileBytes.value,
      mediaType: selectedMediaType.value,
      presets: presetSizes,
    );
    minAchievableKb.value = CompresslyTargetSizeHelper.estimateMinAchievableKb(
      fileBytes: fileBytes.value,
      mediaType: selectedMediaType.value,
      imageWidth: imageWidth.value,
      imageHeight: imageHeight.value,
      hasAlpha: hasAlpha.value,
    );
    if (targetKb.value <= 0) {
      _resetFeasibility();
      return;
    }
    final result = CompresslyTargetSizeHelper.computeFeasibility(
      fileBytes: fileBytes.value,
      targetKb: targetKb.value,
      minAchievableKb: minAchievableKb.value,
    );
    feasibilityStatus.value = result.status;
    feasibilityProgress.value = result.progress;
    feasibilityHint.value = result.hint;
  }
  void _updateRecommendedStrategy() {
    if (isVideo) {
      if (_mediaProbe == null || targetKb.value <= 0) {
        recommendedStrategy.value =
            targetKb.value > 0 ? 'Analyzing file...' : '-';
        return;
      }
      recommendedStrategy.value = CompresslyTargetMediaCompress.buildVideoStrategy(
        probe: _mediaProbe!,
        targetKb: targetKb.value,
        fileBytes: fileBytes.value,
      );
      return;
    }
    if (isAudio) {
      if (_mediaProbe == null || targetKb.value <= 0) {
        recommendedStrategy.value =
            targetKb.value > 0 ? 'Analyzing file...' : '-';
        return;
      }
      recommendedStrategy.value = CompresslyTargetMediaCompress.buildAudioStrategy(
        probe: _mediaProbe!,
        targetKb: targetKb.value,
        fileBytes: fileBytes.value,
      );
      return;
    }
    if (_compressor == null || targetKb.value <= 0) {
      recommendedStrategy.value = '-';
      return;
    }
    recommendedStrategy.value =
        _compressor!.buildRecommendedStrategy(targetKb.value);
  }
  void onStartCompressTap() {
    if (isProcessing.value) return;
    if (filePath.value.isEmpty) {
      errorToast('Please select a file');
      return;
    }
    if (targetKb.value <= 0) {
      errorToast('Please select a target size');
      return;
    }
    if (alreadyMeetsTarget.value) {
      onExportOriginal();
      return;
    }
    onStartCompress();
  }
  Future<void> onExportOriginal() async {
    if (filePath.value.isEmpty) {
      errorToast('Please select a file');
      return;
    }
    _goToResult(
      outputPath: filePath.value,
      outputBytes: fileBytes.value,
    );
  }
  Future<void> onStartCompress() async {
    if (isProcessing.value || filePath.value.isEmpty || targetKb.value <= 0) {
      return;
    }
    if (isImage) {
      await _startImageCompress();
      return;
    }
    if (isVideo || isAudio) {
      await _startMediaCompress();
    }
  }
  Future<void> _startImageCompress() async {
    if (_compressor == null) {
      await _loadImageMeta();
      if (_compressor == null) return;
    }
    try {
      isProcessing.value = true;
      final dir = await getTemporaryDirectory();
      final targetBytes = targetKb.value * 1024;
      final sizeSuffix = _compressor!.buildSizeSuffix(targetKb.value);
      final result = await _compressor!.compressToTarget(
        outputDir: dir.path,
        targetBytes: targetBytes,
        sizeSuffix: sizeSuffix,
      );
      await _handleCompressResult(result);
    } catch (e) {
      errorToast('Compression failed: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> _startMediaCompress() async {
    try {
      isProcessing.value = true;
      final dir = await getTemporaryDirectory();
      final targetBytes = targetKb.value * 1024;
      final sizeSuffix =
          CompresslyTargetMediaCompress.buildSizeSuffix(targetKb.value);
      final result = isVideo
          ? await CompresslyTargetMediaCompress.compressVideoToTarget(
              inputPath: filePath.value,
              outputDir: dir.path,
              targetBytes: targetBytes,
              sizeSuffix: sizeSuffix,
              probe: _mediaProbe,
            )
          : await CompresslyTargetMediaCompress.compressAudioToTarget(
              inputPath: filePath.value,
              outputDir: dir.path,
              targetBytes: targetBytes,
              sizeSuffix: sizeSuffix,
              probe: _mediaProbe,
            );
      await _handleCompressResult(result);
    } catch (e) {
      errorToast('Compression failed: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> _handleCompressResult(TargetCompressResult? result) async {
    if (result == null) {
      errorToast('Compression failed');
      return;
    }
    if (!result.reachedTarget) {
      final minKb = (result.outputBytes / 1024).ceil();
      final accepted = await _showOverTargetDialog(minKb);
      if (accepted != true) return;
    }
    _goToResult(
      outputPath: result.outputPath,
      outputBytes: result.outputBytes,
    );
  }
  Future<bool?> _showOverTargetDialog(int actualKb) async {
    return Get.dialog<bool>(
      AlertDialog(
        title: const Text('Target Not Reached'),
        content: Text(
          'Best achievable size is ~$actualKb KB, which exceeds your target. '
          'Accept this result anyway?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Try Again'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }
  void _goToResult({
    required String outputPath,
    required int outputBytes,
  }) {
    Get.toNamed('/result', arguments: {
      'feature': 'Compress to Size',
      'inputPath': filePath.value,
      'outputPath': outputPath,
      'inputBytes': fileBytes.value,
      'outputBytes': outputBytes,
      'targetKb': targetKb.value,
    });
  }
  String _formatBytes(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
