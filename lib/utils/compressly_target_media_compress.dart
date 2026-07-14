import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path/path.dart' as p;
import 'compressly_target_image_compress.dart';
class MediaProbeInfo {
  final double durationSec;
  final int totalBitrateKbps;
  final int videoBitrateKbps;
  final int audioBitrateKbps;
  final int sampleRateHz;
  final int channelCount;
  final int width;
  final int height;
  final String videoCodec;
  final String audioCodec;
  const MediaProbeInfo({
    required this.durationSec,
    required this.totalBitrateKbps,
    required this.videoBitrateKbps,
    required this.audioBitrateKbps,
    this.sampleRateHz = 0,
    this.channelCount = 0,
    required this.width,
    required this.height,
    required this.videoCodec,
    required this.audioCodec,
  });
}
class CompresslyTargetMediaCompress {
  static const _maxAttempts = 3;
  static const _audioBitrateKbps = 128;
  static Future<MediaProbeInfo?> probe(String path) async {
    try {
      final session = await FFprobeKit.getMediaInformation(path);
      final info = session.getMediaInformation();
      if (info == null) return null;
      final duration = double.tryParse(info.getDuration() ?? '') ?? 0;
      var width = 0;
      var height = 0;
      var videoCodec = '';
      var audioCodec = '';
      var videoBitrateKbps = 0;
      var audioBitrateKbps = 0;
      var sampleRateHz = 0;
      var channelCount = 0;
      for (final stream in info.getStreams()) {
        if (stream.getType() == 'video' && width == 0) {
          width = stream.getWidth() ?? 0;
          height = stream.getHeight() ?? 0;
          videoCodec = stream.getCodec() ?? '';
          videoBitrateKbps =
              _kbpsFromBitrate(stream.getBitrate()) ?? videoBitrateKbps;
        } else if (stream.getType() == 'audio' && audioCodec.isEmpty) {
          audioCodec = stream.getCodec() ?? '';
          audioBitrateKbps =
              _kbpsFromBitrate(stream.getBitrate()) ?? audioBitrateKbps;
          sampleRateHz =
              int.tryParse(stream.getSampleRate() ?? '') ?? sampleRateHz;
          channelCount = _channelsFromStream(stream) ?? channelCount;
        }
      }
      final totalBitrateKbps =
          _kbpsFromBitrate(info.getBitrate()) ?? videoBitrateKbps + audioBitrateKbps;
      var resolvedDuration = duration;
      if (resolvedDuration <= 0 && audioCodec.isNotEmpty) {
        final fileLen = File(path).lengthSync();
        final kbps = audioBitrateKbps > 0
            ? audioBitrateKbps
            : totalBitrateKbps;
        if (kbps > 0 && fileLen > 0) {
          resolvedDuration = (fileLen * 8) / (kbps * 1000);
        }
      }
      if (resolvedDuration <= 0) return null;
      return MediaProbeInfo(
        durationSec: resolvedDuration,
        totalBitrateKbps: totalBitrateKbps,
        videoBitrateKbps: videoBitrateKbps,
        audioBitrateKbps: audioBitrateKbps,
        sampleRateHz: sampleRateHz,
        channelCount: channelCount,
        width: width,
        height: height,
        videoCodec: videoCodec,
        audioCodec: audioCodec,
      );
    } catch (_) {
      return null;
    }
  }
  static String buildSizeSuffix(int targetKb) {
    if (targetKb < 1024) return '${targetKb}KB';
    final mb = targetKb / 1024;
    return mb == mb.roundToDouble()
        ? '${mb.toInt()}MB'
        : '${mb.toStringAsFixed(1)}MB';
  }
  static String buildVideoStrategy({
    required MediaProbeInfo probe,
    required int targetKb,
    required int fileBytes,
  }) {
    if (targetKb <= 0 || fileBytes <= 0) return '-';
    final ratio = (targetKb * 1024) / fileBytes;
    final videoKbps = _estimateVideoBitrateKbps(
      targetBytes: targetKb * 1024,
      durationSec: probe.durationSec,
    );
    final scale = _scaleLabel(probe.width, probe.height, ratio);
    return 'H.264 ${videoKbps}kbps$scale';
  }
  static String buildAudioStrategy({
    required MediaProbeInfo probe,
    required int targetKb,
    required int fileBytes,
  }) {
    if (targetKb <= 0 || fileBytes <= 0) return '-';
    final kbps = _estimateAudioBitrateKbps(
      targetBytes: targetKb * 1024,
      durationSec: probe.durationSec,
      maxKbps: probe.audioBitrateKbps > 0 ? probe.audioBitrateKbps : 320,
    );
    return 'AAC ${kbps}kbps';
  }
  static Future<TargetCompressResult?> compressVideoToTarget({
    required String inputPath,
    required String outputDir,
    required int targetBytes,
    required String sizeSuffix,
    MediaProbeInfo? probe,
  }) async {
    final mediaProbe = probe ?? await CompresslyTargetMediaCompress.probe(inputPath);
    if (mediaProbe == null || mediaProbe.durationSec <= 0) return null;
    final ratio = targetBytes / File(inputPath).lengthSync();
    var videoKbps = _estimateVideoBitrateKbps(
      targetBytes: targetBytes,
      durationSec: mediaProbe.durationSec,
    );
    var maxSide = _maxSideForRatio(mediaProbe.width, mediaProbe.height, ratio);
    TargetCompressResult? best;
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final outputPath = _buildOutputPath(
        outputDir: outputDir,
        inputPath: inputPath,
        sizeSuffix: sizeSuffix,
        ext: 'mp4',
        attempt: attempt,
      );
      final ok = await _encodeVideo(
        inputPath: inputPath,
        outputPath: outputPath,
        videoKbps: videoKbps,
        maxSide: maxSide,
      );
      if (!ok || !File(outputPath).existsSync()) continue;
      final outputBytes = await File(outputPath).length();
      final result = TargetCompressResult(
        outputPath: outputPath,
        outputBytes: outputBytes,
        reachedTarget: outputBytes <= targetBytes,
      );
      best = result;
      if (result.reachedTarget) return result;
      videoKbps = (videoKbps * 0.82).round().clamp(200, 20000);
      maxSide = _reduceMaxSide(maxSide);
    }
    return best;
  }
  static Future<TargetCompressResult?> compressVideoWithSettings({
    required String inputPath,
    required String outputDir,
    required int resolutionIndex,
    required int qualityIndex,
    required int formatIndex,
    MediaProbeInfo? probe,
  }) async {
    final mediaProbe = probe ?? await CompresslyTargetMediaCompress.probe(inputPath);
    if (mediaProbe == null || mediaProbe.durationSec <= 0) return null;
    final fileBytes = File(inputPath).lengthSync();
    final maxSide = maxSideForResolutionIndex(
      resolutionIndex,
      mediaProbe.width,
      mediaProbe.height,
    );
    final videoKbps = videoKbpsForSettings(
      probe: mediaProbe,
      qualityIndex: qualityIndex,
      formatIndex: formatIndex,
      maxSide: maxSide,
      fileBytes: fileBytes,
    );
    final outputPath = p.join(
      outputDir,
      '${p.basenameWithoutExtension(inputPath)}_compressed_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );
    final ok = await _encodeVideo(
      inputPath: inputPath,
      outputPath: outputPath,
      videoKbps: videoKbps,
      maxSide: maxSide,
      useHevc: formatIndex == 1,
    );
    if (!ok || !File(outputPath).existsSync()) return null;
    final outputBytes = await File(outputPath).length();
    return TargetCompressResult(
      outputPath: outputPath,
      outputBytes: outputBytes,
      reachedTarget: outputBytes <= fileBytes,
    );
  }
  static int? maxSideForResolutionIndex(
    int index,
    int width,
    int height,
  ) {
    if (index <= 0 || width <= 0 || height <= 0) return null;
    if (index >= _resolutionMaxSides.length) return null;
    final target = _resolutionMaxSides[index];
    final longest = width > height ? width : height;
    return longest > target ? target : null;
  }
  static int videoKbpsForSettings({
    required MediaProbeInfo probe,
    required int qualityIndex,
    required int formatIndex,
    required int? maxSide,
    required int fileBytes,
  }) {
    const qualityFactors = [0.80, 0.55, 0.35];
    final qualityFactor =
        qualityFactors[qualityIndex.clamp(0, qualityFactors.length - 1)];
    final codecFactor = formatIndex == 1 ? 0.65 : 1.0;
    var baseKbps = probe.videoBitrateKbps;
    if (baseKbps <= 0) {
      baseKbps = _estimateVideoBitrateKbps(
        targetBytes: fileBytes,
        durationSec: probe.durationSec,
      );
    }
    var kbps = baseKbps * qualityFactor;
    if (maxSide != null && probe.width > 0 && probe.height > 0) {
      final longest = probe.width > probe.height ? probe.width : probe.height;
      if (longest > maxSide) {
        final scale = maxSide / longest;
        kbps *= scale * scale;
      }
    }
    return (kbps * codecFactor).round().clamp(200, 20000);
  }
  static const _resolutionMaxSides = [0, 1080, 720, 480];
  static Future<TargetCompressResult?> compressAudioToTarget({
    required String inputPath,
    required String outputDir,
    required int targetBytes,
    required String sizeSuffix,
    MediaProbeInfo? probe,
  }) async {
    final mediaProbe = probe ?? await CompresslyTargetMediaCompress.probe(inputPath);
    if (mediaProbe == null || mediaProbe.durationSec <= 0) return null;
    final maxKbps =
        mediaProbe.audioBitrateKbps > 0 ? mediaProbe.audioBitrateKbps : 320;
    var audioKbps = _estimateAudioBitrateKbps(
      targetBytes: targetBytes,
      durationSec: mediaProbe.durationSec,
      maxKbps: maxKbps,
    );
    TargetCompressResult? best;
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final outputPath = _buildOutputPath(
        outputDir: outputDir,
        inputPath: inputPath,
        sizeSuffix: sizeSuffix,
        ext: 'm4a',
        attempt: attempt,
      );
      final ok = await _encodeAudio(
        inputPath: inputPath,
        outputPath: outputPath,
        audioKbps: audioKbps,
      );
      if (!ok || !File(outputPath).existsSync()) continue;
      final outputBytes = await File(outputPath).length();
      final result = TargetCompressResult(
        outputPath: outputPath,
        outputBytes: outputBytes,
        reachedTarget: outputBytes <= targetBytes,
      );
      best = result;
      if (result.reachedTarget) return result;
      audioKbps = (audioKbps * 0.85).round().clamp(64, maxKbps);
    }
    return best;
  }
  static const _mp3Bitrates = [320, 192, 128, 64];
  static const _aacBitrates = [256, 192, 128, 64];
  static int audioKbpsForSettings({
    required MediaProbeInfo probe,
    required int qualityIndex,
    required int formatIndex,
  }) {
    final q = qualityIndex.clamp(0, _mp3Bitrates.length - 1);
    final maxKbps = probe.audioBitrateKbps > 0 ? probe.audioBitrateKbps : 320;
    if (formatIndex == 1) {
      return _aacBitrates[q].clamp(64, maxKbps);
    }
    if (formatIndex == 2) {
      final codec = probe.audioCodec.toLowerCase();
      if (codec == 'aac' || codec.contains('aac')) {
        return _aacBitrates[q].clamp(64, maxKbps);
      }
      return _mp3Bitrates[q].clamp(64, maxKbps);
    }
    return _mp3Bitrates[q].clamp(64, maxKbps);
  }
  static int estimateAudioBytes({
    required MediaProbeInfo probe,
    required int qualityIndex,
    required int formatIndex,
  }) {
    final kbps = audioKbpsForSettings(
      probe: probe,
      qualityIndex: qualityIndex,
      formatIndex: formatIndex,
    );
    return (kbps * 1000 / 8 * probe.durationSec).round();
  }
  static Future<TargetCompressResult?> compressAudioWithSettings({
    required String inputPath,
    required String outputDir,
    required int formatIndex,
    required int qualityIndex,
    MediaProbeInfo? probe,
  }) async {
    final mediaProbe = probe ?? await CompresslyTargetMediaCompress.probe(inputPath);
    if (mediaProbe == null || mediaProbe.durationSec <= 0) return null;
    final fileBytes = File(inputPath).lengthSync();
    final audioKbps = audioKbpsForSettings(
      probe: mediaProbe,
      qualityIndex: qualityIndex,
      formatIndex: formatIndex,
    );
    final ext = _outputExtForFormat(formatIndex, inputPath);
    final outputPath = p.join(
      outputDir,
      '${p.basenameWithoutExtension(inputPath)}_compressed_${DateTime.now().millisecondsSinceEpoch}.$ext',
    );
    final ok = await _encodeAudioWithFormat(
      inputPath: inputPath,
      outputPath: outputPath,
      audioKbps: audioKbps,
      formatIndex: formatIndex,
      audioCodec: mediaProbe.audioCodec,
    );
    if (!ok || !File(outputPath).existsSync()) return null;
    final outputBytes = await File(outputPath).length();
    return TargetCompressResult(
      outputPath: outputPath,
      outputBytes: outputBytes,
      reachedTarget: outputBytes <= fileBytes,
    );
  }
  static String _outputExtForFormat(int formatIndex, String inputPath) {
    if (formatIndex == 0) return 'mp3';
    if (formatIndex == 1) return 'm4a';
    final ext = p.extension(inputPath).replaceFirst('.', '').toLowerCase();
    if (ext.isEmpty) return 'm4a';
    return ext;
  }
  static int? _channelsFromStream(dynamic stream) {
    final channels = stream.getNumberProperty('channels');
    if (channels != null && channels > 0) return channels.toInt();
    final layout = stream.getChannelLayout()?.toLowerCase() ?? '';
    if (layout == 'mono') return 1;
    if (layout == 'stereo') return 2;
    if (layout.contains('5.1')) return 6;
    if (layout.contains('7.1')) return 8;
    return null;
  }
  static int? _kbpsFromBitrate(String? bitrate) {
    final value = int.tryParse(bitrate ?? '');
    if (value == null || value <= 0) return null;
    return (value / 1000).round();
  }
  static int _estimateVideoBitrateKbps({
    required int targetBytes,
    required double durationSec,
  }) {
    final totalKbps = ((targetBytes * 8) / 1000 / durationSec).round();
    return (totalKbps - _audioBitrateKbps).clamp(200, 20000);
  }
  static int _estimateAudioBitrateKbps({
    required int targetBytes,
    required double durationSec,
    required int maxKbps,
  }) {
    final estimated =
        (((targetBytes * 8) / 1000 / durationSec) * 0.92).round();
    return estimated.clamp(64, maxKbps);
  }
  static String _scaleLabel(int width, int height, double ratio) {
    final maxSide = _maxSideForRatio(width, height, ratio);
    if (maxSide == null || width <= 0 || height <= 0) return '';
    if (maxSide >= (width > height ? width : height)) return '';
    return ', max ${maxSide}p';
  }
  static int? _maxSideForRatio(int width, int height, double ratio) {
    if (width <= 0 || height <= 0) return null;
    final longest = width > height ? width : height;
    if (ratio >= 0.65) return null;
    if (ratio >= 0.4) return longest > 1280 ? 1280 : null;
    if (ratio >= 0.25) return longest > 960 ? 960 : null;
    return longest > 720 ? 720 : null;
  }
  static int? _reduceMaxSide(int? maxSide) {
    if (maxSide == null) return 720;
    if (maxSide > 960) return 960;
    if (maxSide > 720) return 720;
    return 480;
  }
  static String _buildOutputPath({
    required String outputDir,
    required String inputPath,
    required String sizeSuffix,
    required String ext,
    required int attempt,
  }) {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final suffix = attempt == 0 ? '' : '_r$attempt';
    return p.join(
      outputDir,
      '${p.basenameWithoutExtension(inputPath)}_${sizeSuffix}_$ts$suffix.$ext',
    );
  }
  static Future<bool> _encodeVideo({
    required String inputPath,
    required String outputPath,
    required int videoKbps,
    required int? maxSide,
    bool useHevc = false,
  }) async {
    final args = <String>[
      '-y',
      '-i',
      inputPath,
      '-c:v',
      useHevc ? 'libx265' : 'libx264',
      '-preset',
      'fast',
      '-b:v',
      '${videoKbps}k',
      '-maxrate',
      '${videoKbps}k',
      '-bufsize',
      '${videoKbps * 2}k',
    ];
    if (maxSide != null) {
      args.addAll(['-vf', 'scale=$maxSide:-2']);
    }
    args.addAll([
      '-c:a',
      'aac',
      '-b:a',
      '${_audioBitrateKbps}k',
      '-movflags',
      '+faststart',
      outputPath,
    ]);
    return _runFfmpeg(args);
  }
  static Future<bool> _encodeAudio({
    required String inputPath,
    required String outputPath,
    required int audioKbps,
  }) async {
    return _encodeAudioWithFormat(
      inputPath: inputPath,
      outputPath: outputPath,
      audioKbps: audioKbps,
      formatIndex: 1,
      audioCodec: 'aac',
    );
  }
  static Future<bool> _encodeAudioWithFormat({
    required String inputPath,
    required String outputPath,
    required int audioKbps,
    required int formatIndex,
    required String audioCodec,
  }) async {
    final codec = _resolveAudioCodec(formatIndex, audioCodec, outputPath);
    final ext = p.extension(outputPath).replaceFirst('.', '').toLowerCase();
    final args = <String>[
      '-y',
      '-i',
      inputPath,
      '-vn',
      '-c:a',
      codec,
    ];
    if (codec != 'copy') {
      args.addAll(['-b:a', '${audioKbps}k']);
    }
    if (codec == 'libmp3lame' || ext == 'mp3') {
      args.addAll(['-f', 'mp3']);
    } else if (ext == 'm4a' || ext == 'aac') {
      args.addAll(['-f', 'ipod', '-movflags', '+faststart']);
    }
    args.add(outputPath);
    return _runFfmpeg(args);
  }
  static String _resolveAudioCodec(
    int formatIndex,
    String audioCodec,
    String outputPath,
  ) {
    if (formatIndex == 0) return 'libmp3lame';
    if (formatIndex == 1) return 'aac';
    final ext = p.extension(outputPath).replaceFirst('.', '').toLowerCase();
    if (ext == 'mp3') return 'libmp3lame';
    final codec = audioCodec.toLowerCase();
    if (codec == 'mp3' || codec.contains('mp3')) return 'libmp3lame';
    if (codec == 'aac' || codec.contains('aac')) return 'aac';
    if (codec == 'flac') return 'flac';
    if (codec == 'vorbis' || codec == 'ogg') return 'libvorbis';
    return 'aac';
  }
  static Future<bool> _runFfmpeg(List<String> args) async {
    final session = await FFmpegKit.executeWithArguments(args);
    final returnCode = await session.getReturnCode();
    return ReturnCode.isSuccess(returnCode);
  }
}
