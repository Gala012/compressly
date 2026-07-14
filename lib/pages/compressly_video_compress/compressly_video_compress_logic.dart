import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import '../../utils/compressly_target_media_compress.dart';
import '../../utils/index.dart';
class CompresslyVideoCompressLogic extends GetxController {
  static const _supportedExts = {'mp4', 'mov', 'm4v'};
  final _picker = ImagePicker();
  final selectedResolution = 0.obs;
  final selectedQuality = 1.obs;
  final selectedFormat = 0.obs;
  final videoPath = ''.obs;
  final fileBytes = 0.obs;
  final fileName = ''.obs;
  final videoFormat = ''.obs;
  final videoWidth = 0.obs;
  final videoHeight = 0.obs;
  final durationSec = 0.0.obs;
  final videoBitrateKbps = 0.obs;
  final audioBitrateKbps = 0.obs;
  final videoCodec = ''.obs;
  final audioCodec = ''.obs;
  final estimatedBytes = 0.obs;
  final isProcessing = false.obs;
  final isMediaLoading = false.obs;
  final isVideoReady = false.obs;
  final isVideoPlaying = false.obs;
  VideoPlayerController? _videoController;
  MediaProbeInfo? _probe;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    videoPath.value = args?['path'] as String? ?? '';
    ever(selectedResolution, (_) => _recalculateEstimate());
    ever(selectedQuality, (_) => _recalculateEstimate());
    ever(selectedFormat, (_) => _recalculateEstimate());
    if (videoPath.value.isNotEmpty) {
      _initPage();
    }
  }
  @override
  void onReady() {
    super.onReady();
    if (videoPath.value.isEmpty) {
      onPickVideo();
    }
  }
  @override
  void onClose() {
    _disposeVideoPlayer();
    super.onClose();
  }
  VideoPlayerController? get videoController => _videoController;
  bool get hasVideo =>
      videoPath.value.isNotEmpty && File(videoPath.value).existsSync();
  String get emptyStateHint => 'Tap to select a video';
  String get switchVideoLabel =>
      hasVideo ? 'Switch Video' : 'Select Video';
  String get resolutionLabel =>
      videoWidth.value > 0 ? '${videoWidth.value}×${videoHeight.value}' : '-';
  String get durationLabel => _formatDuration(durationSec.value);
  String get frameRateLabel => '-';
  String get bitrateLabel {
    final kbps = videoBitrateKbps.value > 0
        ? videoBitrateKbps.value
        : _probe?.totalBitrateKbps ?? 0;
    if (kbps <= 0) return '-';
    if (kbps >= 1000) return '${(kbps / 1000).toStringAsFixed(1)} Mbps';
    return '$kbps kbps';
  }
  String get videoCodecLabel => _formatCodecLabel(videoCodec.value);
  String get audioCodecLabel => _formatCodecLabel(audioCodec.value);
  String get originalSizeLabel => _formatBytes(fileBytes.value);
  String get estimatedSizeLabel {
    if (estimatedBytes.value <= 0) return '-';
    return '~${_formatBytes(estimatedBytes.value)}';
  }
  String get savingsLabel {
    if (fileBytes.value <= 0 || estimatedBytes.value <= 0) return '-';
    if (estimatedBytes.value >= fileBytes.value) return 'No savings';
    final pct =
        ((fileBytes.value - estimatedBytes.value) / fileBytes.value * 100)
            .round();
    return 'Saves ~$pct%';
  }
  bool get canSaveEstimate =>
      fileBytes.value > 0 &&
      estimatedBytes.value > 0 &&
      estimatedBytes.value < fileBytes.value;
  List<(String, String, String?)> get resolutionOptions {
    final orig = resolutionLabel;
    final longest = videoWidth.value > videoHeight.value
        ? videoWidth.value
        : videoHeight.value;
    return [
      ('Keep Original', orig, null),
      (
        '1080p',
        '1920×1080',
        longest > 0 && longest <= 1080 ? 'Same as original' : null,
      ),
      (
        '720p',
        '1280×720',
        longest > 0 && longest <= 720 ? 'Same as original' : null,
      ),
      (
        '480p',
        '854×480',
        longest > 0 && longest <= 480 ? 'Same as original' : null,
      ),
    ];
  }
  void onResolutionTap(int index) => selectedResolution.value = index;
  void onQualityTap(int index) => selectedQuality.value = index;
  void onFormatTap(int index) => selectedFormat.value = index;
  Future<void> onPickVideo() async {
    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file == null) {
        if (videoPath.value.isEmpty) Get.back();
        return;
      }
      final path = file.path;
      if (path.isEmpty) {
        errorToast('Failed to pick video');
        return;
      }
      final ext = _videoExtFromPick(file);
      if (!_supportedExts.contains(ext)) {
        errorToast('Unsupported format. Supported: MP4, MOV');
        return;
      }
      await _applyVideo(path, ext);
    } catch (e) {
      errorToast('Failed to pick video');
      if (videoPath.value.isEmpty) Get.back();
    }
  }
  Future<void> onPreviewTap() async {
    if (isMediaLoading.value) return;
    if (videoPath.value.isEmpty || !hasVideo) {
      await onPickVideo();
      return;
    }
    await onToggleVideoPlayback();
  }
  Future<void> onToggleVideoPlayback() async {
    if (videoPath.value.isEmpty) return;
    if (!isVideoReady.value) {
      final ready = await _initVideoPlayer(videoPath.value);
      if (!ready) return;
    }
    await onTogglePlayback();
  }
  Future<void> onTogglePlayback() async {
    if (_videoController == null || !isVideoReady.value) return;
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
  Future<void> onStartCompress() async {
    if (isProcessing.value || !hasVideo) return;
    try {
      isProcessing.value = true;
      final dir = await getTemporaryDirectory();
      final result = await CompresslyTargetMediaCompress.compressVideoWithSettings(
        inputPath: videoPath.value,
        outputDir: dir.path,
        resolutionIndex: selectedResolution.value,
        qualityIndex: selectedQuality.value,
        formatIndex: selectedFormat.value,
        probe: _probe,
      );
      if (result == null) {
        errorToast('Compression failed');
        return;
      }
      if (result.outputBytes >= fileBytes.value) {
        errorToast(
          'Could not reduce file size. Try lower quality or resolution.',
        );
        return;
      }
      Get.toNamed(
        '/result',
        arguments: {
          'feature': 'Video Compress',
          'inputPath': videoPath.value,
          'outputPath': result.outputPath,
          'inputBytes': fileBytes.value,
          'outputBytes': result.outputBytes,
        },
      );
    } catch (e) {
      errorToast('Compression failed: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> _initPage() async {
    if (videoPath.value.isEmpty) return;
    if (!File(videoPath.value).existsSync()) {
      errorToast('Video file not found');
      Get.back();
      return;
    }
    var ext = p
        .extension(videoPath.value)
        .replaceFirst('.', '')
        .toLowerCase();
    if (ext.isEmpty) {
      ext = p.basename(videoPath.value).contains('.')
          ? p.extension(p.basename(videoPath.value)).replaceFirst('.', '').toLowerCase()
          : 'mov';
    }
    if (!_supportedExts.contains(ext)) {
      errorToast('Unsupported format. Supported: MP4, MOV');
      Get.back();
      return;
    }
    await _applyVideo(videoPath.value, ext);
  }
  Future<void> _applyVideo(String path, String ext) async {
    await _disposeVideoPlayer();
    _probe = null;
    final file = File(path);
    if (!file.existsSync()) {
      errorToast('Video file not found');
      return;
    }
    final bytes = await file.length();
    if (bytes <= 0) {
      errorToast('Video file is empty or unavailable');
      return;
    }
    videoPath.value = path;
    fileName.value = p.basename(path);
    videoFormat.value = ext.toUpperCase();
    fileBytes.value = bytes;
    await _loadProbe(path);
    await _initVideoPlayer(path);
    _recalculateEstimate();
  }
  Future<void> _loadProbe(String path) async {
    try {
      final probe = await CompresslyTargetMediaCompress.probe(path);
      _probe = probe;
      if (probe == null) {
        errorToast('Failed to analyze video');
        return;
      }
      durationSec.value = probe.durationSec;
      videoWidth.value = probe.width;
      videoHeight.value = probe.height;
      videoBitrateKbps.value = probe.videoBitrateKbps;
      audioBitrateKbps.value = probe.audioBitrateKbps;
      videoCodec.value = probe.videoCodec;
      audioCodec.value = probe.audioCodec;
    } catch (e) {
      errorToast('Failed to analyze video');
    }
  }
  Future<bool> _initVideoPlayer(String path) async {
    if (_videoController != null && isVideoReady.value) return true;
    await _disposeVideoPlayer();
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
      await _disposeVideoPlayer();
      errorToast('Failed to load video');
      return false;
    } finally {
      isMediaLoading.value = false;
    }
  }
  String _videoExtFromPick(XFile file) {
    var ext = p.extension(file.path).replaceFirst('.', '').toLowerCase();
    if (ext.isEmpty && file.name.isNotEmpty) {
      ext = p.extension(file.name).replaceFirst('.', '').toLowerCase();
    }
    final mime = file.mimeType?.toLowerCase() ?? '';
    if (ext.isEmpty && mime.contains('quicktime')) return 'mov';
    if (ext.isEmpty && mime.contains('mp4')) return 'mp4';
    if (ext.isEmpty) return 'mov';
    return ext;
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
  void _recalculateEstimate() {
    if (_probe == null || fileBytes.value <= 0) {
      estimatedBytes.value = 0;
      return;
    }
    final maxSide = CompresslyTargetMediaCompress.maxSideForResolutionIndex(
      selectedResolution.value,
      _probe!.width,
      _probe!.height,
    );
    final videoKbps = CompresslyTargetMediaCompress.videoKbpsForSettings(
      probe: _probe!,
      qualityIndex: selectedQuality.value,
      formatIndex: selectedFormat.value,
      maxSide: maxSide,
      fileBytes: fileBytes.value,
    );
    final audioKbps =
        _probe!.audioBitrateKbps > 0 ? _probe!.audioBitrateKbps : 128;
    estimatedBytes.value =
        ((videoKbps + audioKbps) * 1000 / 8 * _probe!.durationSec).round();
  }
  String _formatDuration(double seconds) {
    if (seconds <= 0) return '-';
    final total = seconds.round();
    final minutes = total ~/ 60;
    final secs = total % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
  String _formatCodecLabel(String codec) {
    if (codec.isEmpty) return '-';
    final value = codec.toLowerCase();
    if (value.contains('264') || value == 'h264') return 'H.264';
    if (value.contains('265') || value == 'hevc') return 'H.265';
    if (value == 'aac') return 'AAC';
    if (value == 'mp3') return 'MP3';
    return codec.toUpperCase();
  }
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '-';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
