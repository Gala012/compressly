import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
class TargetCompressResult {
  final String outputPath;
  final int outputBytes;
  final bool reachedTarget;
  const TargetCompressResult({
    required this.outputPath,
    required this.outputBytes,
    required this.reachedTarget,
  });
}
class CompresslyTargetImageCompress {
  static const _alphaExts = {'png', 'webp'};
  final String inputPath;
  final int imageBytes;
  final int imageWidth;
  final int imageHeight;
  final String imageFormat;
  final bool hasAlpha;
  CompresslyTargetImageCompress({
    required this.inputPath,
    required this.imageBytes,
    required this.imageWidth,
    required this.imageHeight,
    required this.imageFormat,
    required this.hasAlpha,
  });
  static Future<CompresslyTargetImageCompress?> fromPath(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final bytes = await file.length();
      final ext = p.extension(path).toLowerCase().replaceAll('.', '');
      var width = 0;
      var height = 0;
      var alpha = false;
      final raw = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(raw);
      final frame = await codec.getNextFrame();
      width = frame.image.width;
      height = frame.image.height;
      frame.image.dispose();
      if (_alphaExts.contains(ext)) {
        alpha = await _detectTransparency(raw);
      }
      return CompresslyTargetImageCompress(
        inputPath: path,
        imageBytes: bytes,
        imageWidth: width,
        imageHeight: height,
        imageFormat: ext.toUpperCase(),
        hasAlpha: alpha,
      );
    } catch (_) {
      return null;
    }
  }
  static Future<bool> _detectTransparency(Uint8List bytes) async {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null || !decoded.hasAlpha) return false;
      final stepX = (decoded.width / 20).ceil().clamp(1, decoded.width);
      final stepY = (decoded.height / 20).ceil().clamp(1, decoded.height);
      for (var y = 0; y < decoded.height; y += stepY) {
        for (var x = 0; x < decoded.width; x += stepX) {
          if (decoded.getPixel(x, y).a < 255) return true;
        }
      }
    } catch (_) {}
    return false;
  }
  String buildRecommendedStrategy(int targetKb) {
    if (imageBytes <= 0 || targetKb <= 0) return '-';
    final ratio = (targetKb * 1024) / imageBytes;
    final ext = imageFormat.toLowerCase();
    if (hasAlpha && ext == 'png') {
      if (ratio >= 0.7) return 'WebP Q80, keep transparency';
      if (ratio >= 0.4) return 'WebP Q65 + resize';
      return 'WebP Q50 + resize to 1280px';
    }
    if (ext == 'png') {
      if (ratio >= 0.7) return 'JPEG Q80';
      if (ratio >= 0.4) return 'JPEG Q65 + resize';
      return 'JPEG Q50 + resize to 1280px';
    }
    if (ratio >= 0.9) return 'Quality 90%';
    if (ratio >= 0.7) return 'Quality 80%';
    if (ratio >= 0.5) return 'Quality 65%';
    if (ratio >= 0.3) return 'Quality 50% + resize';
    return 'Quality 40% + resize to 960px';
  }
  int? _scaledMaxSide(double scale) {
    if (imageWidth <= 0 || imageHeight <= 0 || scale >= 1.0) return null;
    final maxSide = imageWidth > imageHeight ? imageWidth : imageHeight;
    return (maxSide * scale).round().clamp(480, maxSide);
  }
  Future<TargetCompressResult?> compressToTarget({
    required String outputDir,
    required int targetBytes,
    required String sizeSuffix,
  }) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final basePath = p.join(outputDir, '${p.basenameWithoutExtension(inputPath)}_${sizeSuffix}_$ts');
    final ext = imageFormat.toLowerCase();
    XFile? bestResult;
    var bestBytes = imageBytes;
    if (ext == 'png' && hasAlpha) {
      bestResult = await _compressTransparentPng(
        outputPath: basePath,
        targetBytes: targetBytes,
        bestBytes: bestBytes,
        onBest: (file, bytes) {
          bestResult = file;
          bestBytes = bytes;
        },
      );
    } else if (ext == 'png') {
      bestResult = await _compressOpaquePng(
        outputPath: basePath,
        targetBytes: targetBytes,
      );
    } else {
      bestResult = await _compressJpegLike(
        outputPath: basePath,
        targetBytes: targetBytes,
      );
    }
    if (bestResult == null) return null;
    final outFile = File(bestResult!.path);
    if (!await outFile.exists()) return null;
    final outputBytes = await outFile.length();
    return TargetCompressResult(
      outputPath: bestResult!.path,
      outputBytes: outputBytes,
      reachedTarget: outputBytes <= targetBytes,
    );
  }
  Future<XFile?> _compressAs({
    required String outputPath,
    required CompressFormat format,
    required String ext,
    required int quality,
    int? maxSide,
  }) async {
    final path = '$outputPath.$ext';
    final XFile? result;
    if (maxSide != null) {
      result = await FlutterImageCompress.compressAndGetFile(
        inputPath,
        path,
        quality: quality,
        format: format,
        minWidth: maxSide,
        minHeight: maxSide,
        keepExif: false,
      );
    } else {
      result = await FlutterImageCompress.compressAndGetFile(
        inputPath,
        path,
        quality: quality,
        format: format,
        keepExif: false,
      );
    }
    if (result == null || !await File(result.path).exists()) return null;
    return result;
  }
  Future<int?> _readBytes(XFile? file) async {
    if (file == null) return null;
    final output = File(file.path);
    if (!await output.exists()) return null;
    return output.length();
  }
  Future<XFile?> _compressJpegLike({
    required String outputPath,
    required int targetBytes,
  }) async {
    XFile? bestResult;
    var bestBytes = imageBytes;
    final outputExt = _resolveOutputExt();
    for (final scale in [null, 0.85, 0.7, 0.55, 0.4]) {
      final side = scale == null ? null : _scaledMaxSide(scale);
      var quality = 85;
      while (quality >= 20) {
        final result = await _compressAs(
          outputPath: '${outputPath}_q${quality}_s${side ?? 0}',
          format: outputExt.format,
          ext: outputExt.extension,
          quality: quality,
          maxSide: side,
        );
        if (result == null) break;
        final outBytes = await _readBytes(result);
        if (outBytes == null) break;
        if (outBytes <= targetBytes) return result;
        if (outBytes < bestBytes) {
          bestBytes = outBytes;
          bestResult = result;
        }
        quality -= 10;
      }
      if (bestResult != null && bestBytes <= targetBytes) return bestResult;
    }
    return bestResult;
  }
  Future<XFile?> _compressOpaquePng({
    required String outputPath,
    required int targetBytes,
  }) async {
    XFile? bestResult;
    var bestBytes = imageBytes;
    for (final scale in [null, 0.85, 0.7, 0.55, 0.4]) {
      final side = scale == null ? null : _scaledMaxSide(scale);
      var quality = 85;
      while (quality >= 20) {
        final result = await _compressAs(
          outputPath: '${outputPath}_jpg_q${quality}_s${side ?? 0}',
          format: CompressFormat.jpeg,
          ext: 'jpg',
          quality: quality,
          maxSide: side,
        );
        if (result == null) break;
        final outBytes = await _readBytes(result);
        if (outBytes == null) break;
        if (outBytes <= targetBytes) return result;
        if (outBytes < bestBytes) {
          bestBytes = outBytes;
          bestResult = result;
        }
        quality -= 10;
      }
    }
    return bestResult;
  }
  Future<XFile?> _compressTransparentPng({
    required String outputPath,
    required int targetBytes,
    required int bestBytes,
    required void Function(XFile file, int bytes) onBest,
  }) async {
    XFile? bestResult;
    var currentBest = bestBytes;
    for (final quality in [85, 72, 60, 50, 40]) {
      for (final scale in [null, 0.85, 0.7, 0.55]) {
        final side = scale == null ? null : _scaledMaxSide(scale);
        final result = await _compressAs(
          outputPath: '${outputPath}_webp_q${quality}_s${side ?? 0}',
          format: CompressFormat.webp,
          ext: 'webp',
          quality: quality,
          maxSide: side,
        );
        if (result == null) continue;
        final outBytes = await _readBytes(result);
        if (outBytes == null) continue;
        if (outBytes <= targetBytes) return result;
        if (outBytes < currentBest) {
          currentBest = outBytes;
          bestResult = result;
          onBest(result, outBytes);
        }
      }
    }
    return bestResult;
  }
  ({String extension, CompressFormat format}) _resolveOutputExt() {
    final ext = p.extension(inputPath).toLowerCase();
    if (ext == '.webp') {
      return (extension: 'webp', format: CompressFormat.webp);
    }
    if (ext == '.png' && !hasAlpha) {
      return (extension: 'jpg', format: CompressFormat.jpeg);
    }
    return (extension: 'jpg', format: CompressFormat.jpeg);
  }
  String buildSizeSuffix(int targetKb) {
    if (targetKb < 1024) return '${targetKb}KB';
    final mb = targetKb / 1024;
    return mb == mb.roundToDouble()
        ? '${mb.toInt()}MB'
        : '${mb.toStringAsFixed(1)}MB';
  }
}
