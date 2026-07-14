import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../components/compressly_audio_pick_sheet.dart';
import '../../utils/compressly_target_media_compress.dart';
import '../../utils/index.dart';
class CompresslyAudioCompressLogic extends GetxController {
  final selectedFormat = 0.obs;
  final selectedQuality = 1.obs;
  final audioPath = ''.obs;
  final fileBytes = 0.obs;
  final fileName = ''.obs;
  final audioFormat = ''.obs;
  final durationSec = 0.0.obs;
  final audioBitrateKbps = 0.obs;
  final sampleRateHz = 0.obs;
  final channelCount = 0.obs;
  final audioCodec = ''.obs;
  final estimatedBytes = 0.obs;
  final isProcessing = false.obs;
  final isMediaLoading = false.obs;
  final isAudioPlaying = false.obs;
  MediaProbeInfo? _probe;
  AudioPlayer? _audioPlayer;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    audioPath.value = args?['path'] as String? ?? '';
    ever(selectedFormat, (_) => _recalculateEstimate());
    ever(selectedQuality, (_) => _recalculateEstimate());
    if (audioPath.value.isNotEmpty) {
      _initPage();
    }
  }
  @override
  void onReady() {
    super.onReady();
    if (audioPath.value.isEmpty) {
      onPickAudio();
    }
  }
  @override
  void onClose() {
    _disposeAudioPlayer();
    super.onClose();
  }
  bool get hasAudio =>
      audioPath.value.isNotEmpty && File(audioPath.value).existsSync();
  String get emptyStateHint => 'Tap to browse audio files';
  String get switchAudioLabel => hasAudio ? 'Switch Audio' : 'Select Audio';
  String get durationLabel => _formatDuration(durationSec.value);
  String get bitrateLabel {
    final kbps = audioBitrateKbps.value > 0
        ? audioBitrateKbps.value
        : _probe?.audioBitrateKbps ?? 0;
    if (kbps <= 0) return '-';
    return '$kbps kbps';
  }
  String get sampleRateLabel =>
      sampleRateHz.value > 0 ? '${sampleRateHz.value} Hz' : '-';
  String get channelsLabel {
    if (channelCount.value == 1) return 'Mono';
    if (channelCount.value == 2) return 'Stereo';
    if (channelCount.value > 0) return '${channelCount.value} ch';
    return '-';
  }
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
  void onFormatTap(int index) => selectedFormat.value = index;
  void onQualityTap(int index) => selectedQuality.value = index;
  Future<void> onPickAudio() async {
    try {
      isMediaLoading.value = true;
      final path = await CompresslyAudioPickSheet.pick();
      isMediaLoading.value = false;
      if (path == null || path.isEmpty) {
        if (audioPath.value.isEmpty) Get.back();
        return;
      }
      final ext = CompresslyAudioPickSheet.extensionFrom(
        path,
        p.basename(path),
      );
      if (!CompresslyAudioPickSheet.isSupportedExtension(ext)) {
        errorToast('Unsupported format. Supported: MP3, AAC, M4A, WAV');
        if (audioPath.value.isEmpty) Get.back();
        return;
      }
      await _applyAudio(path, ext.isEmpty ? 'm4a' : ext);
    } catch (e) {
      isMediaLoading.value = false;
      errorToast('Failed to pick file');
      if (audioPath.value.isEmpty) Get.back();
    }
  }
  Future<void> onPreviewTap() async {
    if (isMediaLoading.value) return;
    if (audioPath.value.isEmpty || !hasAudio) {
      await onPickAudio();
      return;
    }
    await onToggleAudioPlayback();
  }
  Future<void> onToggleAudioPlayback() async {
    if (audioPath.value.isEmpty) return;
    if (_audioPlayer == null) {
      final ready = await _initAudioPlayer(audioPath.value);
      if (!ready) return;
    }
    try {
      if (isAudioPlaying.value) {
        await _audioPlayer!.pause();
      } else {
        await _audioPlayer!.play(DeviceFileSource(audioPath.value));
      }
    } catch (e) {
      errorToast('Failed to play audio');
    }
  }
  Future<void> onStartCompress() async {
    if (isProcessing.value || !hasAudio) return;
    try {
      isProcessing.value = true;
      final dir = await getTemporaryDirectory();
      final result = await CompresslyTargetMediaCompress.compressAudioWithSettings(
        inputPath: audioPath.value,
        outputDir: dir.path,
        formatIndex: selectedFormat.value,
        qualityIndex: selectedQuality.value,
        probe: _probe,
      );
      if (result == null) {
        errorToast('Compression failed');
        return;
      }
      if (result.outputBytes >= fileBytes.value) {
        errorToast(
          'Could not reduce file size. Try lower quality or format.',
        );
        return;
      }
      Get.toNamed(
        '/result',
        arguments: {
          'feature': 'Audio Compress',
          'inputPath': audioPath.value,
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
    if (audioPath.value.isEmpty) return;
    if (!File(audioPath.value).existsSync()) {
      errorToast('Audio file not found');
      Get.back();
      return;
    }
    var ext = p
        .extension(audioPath.value)
        .replaceFirst('.', '')
        .toLowerCase();
    if (ext.isEmpty) {
      ext = CompresslyAudioPickSheet.extensionFrom(
        audioPath.value,
        p.basename(audioPath.value),
      );
    }
    if (!CompresslyAudioPickSheet.isSupportedExtension(ext)) {
      errorToast('Unsupported format. Supported: MP3, AAC, M4A, WAV');
      Get.back();
      return;
    }
    await _applyAudio(audioPath.value, ext.isEmpty ? 'm4a' : ext);
  }
  Future<void> _applyAudio(String path, String ext) async {
    await _disposeAudioPlayer();
    _probe = null;
    final file = File(path);
    if (!file.existsSync()) {
      errorToast('Audio file not found');
      return;
    }
    final bytes = await file.length();
    if (bytes <= 0) {
      errorToast('Audio file is empty or unavailable');
      return;
    }
    audioPath.value = path;
    fileName.value = p.basename(path);
    audioFormat.value = ext.toUpperCase();
    fileBytes.value = bytes;
    await _loadProbe(path);
    _recalculateEstimate();
  }
  Future<void> _loadProbe(String path) async {
    try {
      final probe = await CompresslyTargetMediaCompress.probe(path);
      _probe = probe;
      if (probe == null) {
        errorToast('Failed to analyze audio');
        return;
      }
      durationSec.value = probe.durationSec;
      audioBitrateKbps.value = probe.audioBitrateKbps;
      sampleRateHz.value = probe.sampleRateHz;
      channelCount.value = probe.channelCount;
      audioCodec.value = probe.audioCodec;
    } catch (e) {
      errorToast('Failed to analyze audio');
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
  Future<void> _disposeAudioPlayer() async {
    await _audioPlayer?.stop();
    await _audioPlayer?.dispose();
    _audioPlayer = null;
    isAudioPlaying.value = false;
  }
  void _recalculateEstimate() {
    if (_probe == null || fileBytes.value <= 0) {
      estimatedBytes.value = 0;
      return;
    }
    estimatedBytes.value = CompresslyTargetMediaCompress.estimateAudioBytes(
      probe: _probe!,
      qualityIndex: selectedQuality.value,
      formatIndex: selectedFormat.value,
    );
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
    if (value == 'aac') return 'AAC';
    if (value == 'mp3' || value.contains('mp3')) return 'MP3';
    if (value == 'flac') return 'FLAC';
    if (value == 'vorbis') return 'Vorbis';
    return codec.toUpperCase();
  }
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '-';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
