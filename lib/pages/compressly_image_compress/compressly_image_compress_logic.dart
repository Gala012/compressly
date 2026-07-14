import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../utils/index.dart';
class CompresslyImageCompressLogic extends GetxController {
  static const _supportedExts = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
    'heif',
    'avif',
  };
  static const _heicExts = {'avif', 'heic', 'heif'};
  static const _alphaExts = {'png', 'webp'};
  static const _shareTargetKb = 2048;
  static const _scenarioSocialShare = 'Social Share';
  final selectedMode = 0.obs;
  final selectedQualityLevel = 1.obs;
  final isProcessing = false.obs;
  final isEstimating = false.obs;
  final imagePath = ''.obs;
  final imageBytes = 0.obs;
  final imageWidth = 0.obs;
  final imageHeight = 0.obs;
  final imageFormat = ''.obs;
  final recommendedMode = 0.obs;
  final scenarioTitle = ''.obs;
  final scenarioReason = ''.obs;
  final previewPath = ''.obs;
  final previewAvailable = false.obs;
  final comparePosition = 0.5.obs;
  final quickTargetKb = 0.obs;
  final removeExif = false.obs;
  final hasAlpha = false.obs;
  final showTransparencyWarning = false.obs;
  bool showModeSwitcher = true;
  bool _modeManuallyChanged = false;
  bool _exifDefaultApplied = false;
  final _picker = ImagePicker();
  String? _previewTempPath;
  int _previewGeneration = 0;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    imagePath.value = args?['path'] as String? ?? '';
    final mode = args?['mode'] as String?;
    if (mode != null) {
      showModeSwitcher = false;
      selectedMode.value = mode == 'avif' || mode == 'heic' ? 1 : 0;
    }
    ever(selectedMode, (_) => _onCompressSettingsChanged());
    ever(selectedQualityLevel, (_) => _onCompressSettingsChanged());
    ever(quickTargetKb, (_) => _onCompressSettingsChanged());
    _initPage();
  }
  @override
  void onClose() {
    _cleanupPreviewFile();
    super.onClose();
  }
  String get pageTitle {
    if (!showModeSwitcher) {
      return isSmartMode ? 'Smart Compress' : 'Max Compress';
    }
    return 'Image Compress';
  }
  bool get isSmartMode => selectedMode.value == 0;
  bool get isAlreadyHeic =>
      _heicExts.contains(imageFormat.value.toLowerCase());
  bool get imageExists =>
      imagePath.value.isNotEmpty && File(imagePath.value).existsSync();
  bool get showRecommendationAction =>
      selectedMode.value != recommendedMode.value &&
      scenarioTitle.value.isNotEmpty;
  String get modeSubtitle => isSmartMode
      ? 'Keep original format, balance quality & size'
      : 'HEIC format, smallest file size';
  String get outputFormatLabel => isSmartMode ? 'Same format' : 'HEIC';
  String get resolutionLabel =>
      imageWidth.value > 0 ? '${imageWidth.value} × ${imageHeight.value}' : '-';
  int get qualityValue =>
      isSmartMode ? [90, 85, 75][selectedQualityLevel.value] : 75;
  String get originalSizeLabel {
    if (imageBytes.value <= 0) return '-';
    return _formatBytes(imageBytes.value);
  }
  Future<void> _initPage() async {
    if (imagePath.value.isEmpty) {
      errorToast('No image selected');
      Get.back();
      return;
    }
    await _loadImageInfo();
    if (!_supportedExts.contains(imageFormat.value.toLowerCase())) {
      errorToast('Unsupported format. Supported: JPEG, PNG, HEIC, WebP');
      Get.back();
      return;
    }
    _computeScenarioRecommendation();
    if (showModeSwitcher && !_modeManuallyChanged) {
      selectedMode.value = recommendedMode.value;
    }
    _applyScenarioDefaults();
    _validateImage();
    await _runPreview();
  }
  void _validateImage() {
    if (!isSmartMode && isAlreadyHeic) {
      errorToast('Image is already in HEIC format');
    }
  }
  Future<void> _loadImageInfo() async {
    try {
      if (imagePath.value.isEmpty) return;
      final file = File(imagePath.value);
      if (!await file.exists()) {
        errorToast('Image file not found');
        return;
      }
      imageBytes.value = await file.length();
      final ext = p
          .extension(imagePath.value)
          .toLowerCase()
          .replaceAll('.', '');
      imageFormat.value = ext.toUpperCase();
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      imageWidth.value = frame.image.width;
      imageHeight.value = frame.image.height;
      frame.image.dispose();
      await _detectTransparency(Uint8List.fromList(bytes));
    } catch (e) {
      errorToast('Failed to load image info');
    }
  }
  Future<void> _detectTransparency(Uint8List bytes) async {
    hasAlpha.value = false;
    showTransparencyWarning.value = false;
    final ext = imageFormat.value.toLowerCase();
    if (!_alphaExts.contains(ext)) return;
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return;
      hasAlpha.value = decoded.hasAlpha && _hasTransparentPixels(decoded);
      showTransparencyWarning.value = hasAlpha.value;
    } catch (_) {}
  }
  bool _hasTransparentPixels(img.Image image) {
    if (!image.hasAlpha) return false;
    final stepX = (image.width / 20).ceil().clamp(1, image.width);
    final stepY = (image.height / 20).ceil().clamp(1, image.height);
    for (var y = 0; y < image.height; y += stepY) {
      for (var x = 0; x < image.width; x += stepX) {
        if (image.getPixel(x, y).a < 255) return true;
      }
    }
    return false;
  }
  void _computeScenarioRecommendation() {
    final ext = imageFormat.value.toLowerCase();
    final bytes = imageBytes.value;
    if (_alphaExts.contains(ext) && hasAlpha.value) {
      recommendedMode.value = 0;
      scenarioTitle.value = 'Design / Logo';
      scenarioReason.value = 'Keep PNG format to preserve transparency';
      return;
    }
    if (_heicExts.contains(ext)) {
      recommendedMode.value = 0;
      scenarioTitle.value = 'Already Optimized';
      scenarioReason.value = 'Image is already in an efficient format';
      return;
    }
    if (bytes > 5 * 1024 * 1024 && (ext == 'jpg' || ext == 'jpeg')) {
      recommendedMode.value = 1;
      scenarioTitle.value = 'Storage Saving';
      scenarioReason.value = 'Large JPEG benefits from Max compression';
      return;
    }
    if (bytes >= 2 * 1024 * 1024 &&
        bytes <= 5 * 1024 * 1024 &&
        (ext == 'jpg' || ext == 'jpeg')) {
      recommendedMode.value = 0;
      scenarioTitle.value = _scenarioSocialShare;
      scenarioReason.value = 'Balance quality and size for messaging apps';
      return;
    }
    if (bytes >= 2 * 1024 * 1024 && ext == 'png') {
      recommendedMode.value = 0;
      scenarioTitle.value = 'Large PNG';
      scenarioReason.value = 'Try lower quality or Max Compress to reduce size';
      return;
    }
    if (bytes > 5 * 1024 * 1024 && ext == 'png') {
      recommendedMode.value = 1;
      scenarioTitle.value = 'Storage Saving';
      scenarioReason.value = 'Large PNG benefits from Max compression';
      return;
    }
    if (bytes < 500 * 1024) {
      recommendedMode.value = 0;
      scenarioTitle.value = 'Lightweight Share';
      scenarioReason.value =
          'Small file — you can still compress or remove EXIF';
      return;
    }
    recommendedMode.value = 0;
    scenarioTitle.value = 'General Use';
    scenarioReason.value = 'Smart Compress works well for most photos';
  }
  void _applyScenarioDefaults() {
    if (quickTargetKb.value == _shareTargetKb && !_exifDefaultApplied) {
      removeExif.value = true;
      _exifDefaultApplied = true;
      return;
    }
    if ((scenarioTitle.value == _scenarioSocialShare) && !_exifDefaultApplied) {
      removeExif.value = true;
      _exifDefaultApplied = true;
    }
  }
  void _onCompressSettingsChanged() {
    if (imagePath.value.isEmpty) return;
    _runPreview();
  }
  Future<void> _runPreview() async {
    if (imagePath.value.isEmpty || imageWidth.value <= 0) return;
    if (!isSmartMode && isAlreadyHeic) {
      previewAvailable.value = false;
      previewPath.value = '';
      return;
    }
    final generation = ++_previewGeneration;
    isEstimating.value = true;
    try {
      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      _cleanupPreviewFile();
      const previewMaxSide = 1080;
      final previewResult = await _compressAtQuality(
        outputPath: '${dir.path}/compressly_preview_$ts',
        quality: qualityValue,
        maxSide: previewMaxSide,
      );
      if (generation != _previewGeneration) return;
      if (previewResult != null && await File(previewResult.path).exists()) {
        _previewTempPath = previewResult.path;
        previewPath.value = previewResult.path;
        previewAvailable.value = true;
      } else {
        previewAvailable.value = false;
        previewPath.value = '';
      }
    } catch (_) {
      if (generation != _previewGeneration) return;
      previewAvailable.value = false;
      previewPath.value = '';
    } finally {
      isEstimating.value = false;
    }
  }
  Future<XFile?> _compressAtQuality({
    required String outputPath,
    required int quality,
    int? maxSide,
  }) async {
    if (isSmartMode) {
      return _compressSmart(
        outputPath: outputPath,
        quality: quality,
        sampleMaxSide: maxSide,
      );
    }
    return _compressMax(
      outputPath: outputPath,
      quality: quality,
      maxSide: maxSide,
    );
  }
  void _cleanupPreviewFile() {
    final path = _previewTempPath;
    if (path != null) {
      try {
        final file = File(path);
        if (file.existsSync()) file.deleteSync();
      } catch (_) {}
      _previewTempPath = null;
    }
    previewPath.value = '';
  }
  ({String extension, CompressFormat format}) _resolveSmartOutput() {
    final ext = p.extension(imagePath.value).toLowerCase();
    if (ext == '.png') return (extension: 'png', format: CompressFormat.png);
    if (ext == '.webp') return (extension: 'webp', format: CompressFormat.webp);
    return (extension: 'jpg', format: CompressFormat.jpeg);
  }
  int _maxImageSide() {
    if (imageWidth.value <= 0 || imageHeight.value <= 0) return 0;
    return imageWidth.value > imageHeight.value
        ? imageWidth.value
        : imageHeight.value;
  }
  int? _scaledMaxSide(double scale) {
    final maxSide = _maxImageSide();
    if (maxSide <= 0 || scale >= 1.0) return null;
    return (maxSide * scale).round().clamp(480, maxSide);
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
        imagePath.value, path,
        quality: quality, format: format,
        minWidth: maxSide, minHeight: maxSide,
        keepExif: !removeExif.value,
      );
    } else {
      result = await FlutterImageCompress.compressAndGetFile(
        imagePath.value, path,
        quality: quality, format: format,
        keepExif: !removeExif.value,
      );
    }
    if (result == null || !await File(result.path).exists()) return null;
    return result;
  }
  Future<int?> _readFileBytes(XFile? file) async {
    if (file == null) return null;
    final output = File(file.path);
    if (!await output.exists()) return null;
    return output.length();
  }
  Future<XFile?> _compressMax({
    required String outputPath,
    required int quality,
    int? maxSide,
  }) async {
    const attempts = [
      (CompressFormat.heic, 'heic'),
      (CompressFormat.jpeg, 'jpg'),
    ];
    for (final (format, ext) in attempts) {
      final result = await _compressAs(
        outputPath: '${outputPath}_$ext',
        format: format,
        ext: ext,
        quality: quality,
        maxSide: maxSide,
      );
      if (result != null) return result;
    }
    return null;
  }
  Future<XFile?> _compressSmart({
    required String outputPath,
    required int quality,
    int? sampleMaxSide,
  }) {
    final output = _resolveSmartOutput();
    return _compressAs(
      outputPath: outputPath,
      format: output.format,
      ext: output.extension,
      quality: quality,
      maxSide: sampleMaxSide,
    );
  }
  void onBackTap() => Get.back();
  void onModeTap(int index) {
    if (selectedMode.value == index) return;
    _modeManuallyChanged = true;
    selectedMode.value = index;
    _validateImage();
  }
  void onApplyRecommendation() {
    selectedMode.value = recommendedMode.value;
    _modeManuallyChanged = true;
    _validateImage();
  }
  void onQuickTargetTap(int kb) {
    quickTargetKb.value = quickTargetKb.value == kb ? 0 : kb;
    if (quickTargetKb.value == _shareTargetKb) {
      scenarioTitle.value = _scenarioSocialShare;
      scenarioReason.value = 'Target size ≤2MB for messaging apps';
      if (!_exifDefaultApplied) {
        removeExif.value = true;
        _exifDefaultApplied = true;
      }
    } else {
      _computeScenarioRecommendation();
    }
  }
  void onQualityLevelTap(int index) {
    if (!isSmartMode || selectedQualityLevel.value == index) return;
    selectedQualityLevel.value = index;
  }
  void onRemoveExifChanged(bool value) {
    removeExif.value = value;
    _exifDefaultApplied = true;
    _runPreview();
  }
  void onComparePositionChanged(double value) {
    comparePosition.value = value.clamp(0.0, 1.0);
  }
  Future<void> onRePickImage() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;
      imagePath.value = file.path;
      _modeManuallyChanged = false;
      _exifDefaultApplied = false;
      quickTargetKb.value = 0;
      await _loadImageInfo();
      if (!_supportedExts.contains(imageFormat.value.toLowerCase())) {
        errorToast(
          'Unsupported format. Supported: JPEG, PNG, HEIC, WebP',
        );
        return;
      }
      _computeScenarioRecommendation();
      if (showModeSwitcher && !_modeManuallyChanged) {
        selectedMode.value = recommendedMode.value;
      }
      _applyScenarioDefaults();
      _validateImage();
      await _runPreview();
    } catch (e) {
      errorToast('Failed to pick image');
    }
  }
  Future<void> onStartCompress() async {
    if (isProcessing.value || imagePath.value.isEmpty) return;
    if (!isSmartMode && isAlreadyHeic) {
      errorToast('Image is already in HEIC format');
      return;
    }
    try {
      isProcessing.value = true;
      final XFile? result;
      if (quickTargetKb.value > 0) {
        result = await _compressToTarget(quickTargetKb.value * 1024);
      } else {
        result = await _compressSinglePass();
      }
      if (result == null) {
        errorToast('Compression failed');
        return;
      }
      final outputBytes = await _readFileBytes(result);
      if (outputBytes == null) {
        errorToast('Compression failed');
        return;
      }
      if (quickTargetKb.value > 0 && outputBytes > quickTargetKb.value * 1024) {
        errorToast(
          'Could not reach 2MB. Best: ${(outputBytes / 1024).toStringAsFixed(0)} KB',
        );
      } else if (outputBytes >= imageBytes.value) {
        errorToast(
          isSmartMode
              ? 'Could not reduce file size. Try Max Compress or lower quality.'
              : 'File is already in optimal state',
        );
        return;
      }
      Get.toNamed(
        '/result',
        arguments: {
          'feature': isSmartMode ? 'Smart Compress' : 'Max HEIC',
          'inputPath': imagePath.value,
          'outputPath': result.path,
          'inputBytes': imageBytes.value,
          'outputBytes': outputBytes,
        },
      );
    } catch (e) {
      errorToast('Compression failed: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<XFile?> _compressSmartWithFallback({
    required String outputPath,
    required int startQuality,
    int? sampleMaxSide,
    int? targetBytes,
  }) async {
    final ext = p.extension(imagePath.value).toLowerCase();
    if (ext == '.png') {
      return hasAlpha.value
          ? _compressTransparentPng(
              outputPath: outputPath,
              sampleMaxSide: sampleMaxSide,
              targetBytes: targetBytes,
            )
          : _compressOpaquePng(
              outputPath: outputPath,
              startQuality: startQuality,
              sampleMaxSide: sampleMaxSide,
              targetBytes: targetBytes,
            );
    }
    return _compressJpegLike(
      outputPath: outputPath,
      startQuality: startQuality,
      sampleMaxSide: sampleMaxSide,
      targetBytes: targetBytes,
    );
  }
  Future<XFile?> _compressJpegLike({
    required String outputPath,
    required int startQuality,
    int? sampleMaxSide,
    int? targetBytes,
  }) async {
    XFile? bestResult;
    var bestBytes = imageBytes.value;
    final output = _resolveSmartOutput();
    final scales = sampleMaxSide != null ? [null] : [null, 0.8, 0.6];
    for (final scale in scales) {
      final side = scale == null ? sampleMaxSide : _scaledMaxSide(scale);
      var quality = startQuality;
      while (quality >= 20) {
        final result = await _compressAs(
          outputPath: '${outputPath}_q${quality}_s${side ?? 0}',
          format: output.format,
          ext: output.extension,
          quality: quality,
          maxSide: side,
        );
        if (result == null) break;
        final outBytes = await _readFileBytes(result);
        if (outBytes == null) break;
        if (targetBytes != null && outBytes <= targetBytes) return result;
        if (outBytes < bestBytes) {
          bestBytes = outBytes;
          bestResult = result;
          if (outBytes < imageBytes.value * 0.8) break;
        }
        quality -= 10;
      }
      if (targetBytes == null && bestResult != null &&
          bestBytes < imageBytes.value * 0.85) {
        break;
      }
    }
    return bestResult;
  }
  Future<XFile?> _compressOpaquePng({
    required String outputPath,
    required int startQuality,
    int? sampleMaxSide,
    int? targetBytes,
  }) async {
    XFile? bestResult;
    var bestBytes = imageBytes.value;
    final scales = sampleMaxSide != null ? [null] : [null, 0.8, 0.6];
    for (final scale in scales) {
      final side = scale == null ? sampleMaxSide : _scaledMaxSide(scale);
      var quality = startQuality;
      while (quality >= 20) {
        final result = await _compressAs(
          outputPath: '${outputPath}_jpg_q${quality}_s${side ?? 0}',
          format: CompressFormat.jpeg,
          ext: 'jpg',
          quality: quality,
          maxSide: side,
        );
        if (result == null) break;
        final outBytes = await _readFileBytes(result);
        if (outBytes == null) break;
        if (targetBytes != null && outBytes <= targetBytes) return result;
        if (outBytes < bestBytes) {
          bestBytes = outBytes;
          bestResult = result;
          if (outBytes < imageBytes.value * 0.8) break;
        }
        quality -= 10;
      }
      if (bestResult != null) {
        if (targetBytes == null) return bestResult;
        if (bestBytes <= targetBytes) return bestResult;
      }
    }
    return bestResult;
  }
  Future<XFile?> _compressTransparentPng({
    required String outputPath,
    int? sampleMaxSide,
    int? targetBytes,
  }) async {
    XFile? bestResult;
    var bestBytes = imageBytes.value;
    final scales = sampleMaxSide != null ? [null] : [null, 0.8, 0.6];
    for (final quality in [85, 72, 60]) {
      for (final scale in scales) {
        final side = scale == null ? sampleMaxSide : _scaledMaxSide(scale);
        final result = await _compressAs(
          outputPath: '${outputPath}_webp_q${quality}_s${side ?? 0}',
          format: CompressFormat.webp,
          ext: 'webp',
          quality: quality,
          maxSide: side,
        );
        if (result == null) continue;
        final outBytes = await _readFileBytes(result);
        if (outBytes == null) continue;
        if (targetBytes != null && outBytes <= targetBytes) return result;
        if (outBytes < bestBytes) {
          bestBytes = outBytes;
          bestResult = result;
        }
      }
      if (targetBytes == null && bestResult != null &&
          bestBytes < imageBytes.value) {
        return bestResult;
      }
    }
    return bestResult;
  }
  Future<XFile?> _compressSinglePass() async {
    final dir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    if (isSmartMode) {
      return _compressSmartWithFallback(
        outputPath: '${dir.path}/compressly_$ts',
        startQuality: qualityValue,
      );
    }
    XFile? bestResult;
    var bestBytes = imageBytes.value;
    for (final scale in [null, 0.85, 0.7]) {
      final side = scale == null ? null : _scaledMaxSide(scale);
      for (final quality in [75, 60]) {
        final result = await _compressMax(
          outputPath: '${dir.path}/compressly_${ts}_q${quality}_s${side ?? 0}',
          quality: quality,
          maxSide: side,
        );
        if (result == null) continue;
        final outBytes = await _readFileBytes(result);
        if (outBytes == null) continue;
        if (outBytes < bestBytes) {
          bestBytes = outBytes;
          bestResult = result;
          if (outBytes < imageBytes.value * 0.8) return bestResult;
        }
      }
    }
    return bestResult;
  }
  Future<XFile?> _compressToTarget(int targetBytes) async {
    final dir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    if (isSmartMode) {
      return _compressSmartWithFallback(
        outputPath: '${dir.path}/compressly_target_$ts',
        startQuality: qualityValue,
        targetBytes: targetBytes,
      );
    }
    XFile? bestResult;
    var bestBytes = imageBytes.value;
    for (final scale in [null, 0.85, 0.7, 0.55, 0.4]) {
      final side = scale == null ? null : _scaledMaxSide(scale);
      var quality = qualityValue;
      while (quality >= 20) {
        final result = await _compressMax(
          outputPath:
              '${dir.path}/compressly_target_${ts}_q${quality}_s${side ?? 0}',
          quality: quality,
          maxSide: side,
        );
        if (result == null) break;
        final outBytes = await _readFileBytes(result);
        if (outBytes == null) break;
        if (outBytes <= targetBytes) return result;
        if (outBytes < bestBytes) {
          bestBytes = outBytes;
          bestResult = result;
        }
        quality -= 15;
      }
    }
    return bestResult;
  }
  String _formatBytes(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
