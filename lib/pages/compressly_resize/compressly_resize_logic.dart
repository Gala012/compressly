import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../utils/index.dart';
enum ResizeFitMode { stretch, crop, fit }
class CompresslyResizeLogic extends GetxController {
  static const _supportedExts = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
    'heif',
  };
  static const _maxPixel = 8192;
  final fitMode = ResizeFitMode.stretch.obs;
  final isLocked = true.obs;
  final isProcessing = false.obs;
  final isLoading = false.obs;
  final alsoCompressAfter = false.obs;
  final selectedPreset = Rx<String?>(null);
  final widthText = ''.obs;
  final heightText = ''.obs;
  final recommendedTitle = ''.obs;
  final recommendedReason = ''.obs;
  final recommendedPresetName = Rx<String?>(null);
  final recommendedPresetW = 0.obs;
  final recommendedPresetH = 0.obs;
  final recommendationApplied = false.obs;
  String imagePath = '';
  String imageFormat = '';
  int originalWidth = 0;
  int originalHeight = 0;
  int originalBytes = 0;
  bool _hasAlpha = false;
  final _picker = ImagePicker();
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    final path = args?['path'] as String? ?? '';
    if (path.isNotEmpty && File(path).existsSync()) {
      imagePath = path;
      _setImagePath(path);
    }
  }
  @override
  void onReady() {
    super.onReady();
    if (!hasImage) {
      onPickImage();
    }
  }
  Future<void> onPickImage() async {
    if (isLoading.value || isProcessing.value) return;
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;
      await _setImagePath(file.path);
    } catch (_) {
      errorToast('Failed to pick image');
    }
  }
  Future<void> _setImagePath(String path) async {
    if (path.isEmpty) return;
    isLoading.value = true;
    update();
    final file = File(path);
    if (!await file.exists()) {
      isLoading.value = false;
      errorToast('Image file not found');
      update();
      return;
    }
    final ext = p.extension(path).replaceFirst('.', '').toLowerCase();
    if (!_supportedExts.contains(ext)) {
      isLoading.value = false;
      errorToast('Unsupported format. Supported: JPEG, PNG, HEIC, WebP');
      update();
      return;
    }
    imagePath = path;
    imageFormat = ext;
    originalWidth = 0;
    originalHeight = 0;
    originalBytes = 0;
    selectedPreset.value = null;
    recommendationApplied.value = false;
    recommendedTitle.value = '';
    recommendedReason.value = '';
    await _loadImageInfo();
    if (originalWidth == 0 || originalHeight == 0) {
      imagePath = '';
      isLoading.value = false;
      errorToast('Failed to read image');
      update();
      return;
    }
    _computeScenarioRecommendation();
    isLoading.value = false;
    update();
  }
  Future<void> _loadImageInfo() async {
    try {
      originalBytes = await File(imagePath).length();
      final bytes = await File(imagePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      originalWidth = frame.image.width;
      originalHeight = frame.image.height;
      frame.image.dispose();
      _hasAlpha = false;
      if (imageFormat == 'png' || imageFormat == 'webp') {
        final decoded = img.decodeImage(bytes);
        _hasAlpha = decoded?.hasAlpha ?? false;
      }
      widthText.value = '$originalWidth';
      heightText.value = '$originalHeight';
      update();
    } catch (_) {
      errorToast('Failed to load image info');
    }
  }
  String get originalSizeLabel => _formatBytes(originalBytes);
  String get originalDimensionLabel =>
      originalWidth > 0 ? '$originalWidth × $originalHeight' : '-';
  bool get imageExists =>
      imagePath.isNotEmpty && File(imagePath).existsSync();
  bool get hasImage => imageExists;
  bool get showRecommendationCard =>
      hasImage &&
      recommendedTitle.value.isNotEmpty &&
      !recommendationApplied.value;
  bool get aspectRatioDiffers {
    if (originalWidth == 0 || originalHeight == 0) return false;
    final ow = outputWidth;
    final oh = outputHeight;
    if (ow <= 0 || oh <= 0) return false;
    final srcAspect = originalWidth / originalHeight;
    final outAspect = ow / oh;
    return (srcAspect - outAspect).abs() > 0.02;
  }
  double get previewAspectRatio {
    final w = outputWidth;
    final h = outputHeight;
    if (w <= 0 || h <= 0) return 1;
    return w / h;
  }
  int get outputWidth =>
      _clampPixel(int.tryParse(widthText.value) ?? originalWidth);
  int get outputHeight =>
      _clampPixel(int.tryParse(heightText.value) ?? originalHeight);
  bool get isUpscale =>
      outputWidth > originalWidth || outputHeight > originalHeight;
  int get estimatedOutputBytes {
    if (originalBytes <= 0 || originalWidth <= 0 || originalHeight <= 0) {
      return 0;
    }
    final ow = outputWidth;
    final oh = outputHeight;
    if (ow <= 0 || oh <= 0) return 0;
    final pixelRatio =
        (ow * oh) / (originalWidth * originalHeight).clamp(1, 1 << 30);
    var estimate = originalBytes * pixelRatio;
    if (fitMode.value == ResizeFitMode.fit && aspectRatioDiffers) {
      estimate *= 1.05;
    }
    switch (imageFormat) {
      case 'png':
        estimate *= _hasAlpha ? 1.05 : 0.95;
        break;
      case 'jpg':
      case 'jpeg':
        estimate *= 0.82;
        break;
      case 'webp':
      case 'heic':
      case 'heif':
        estimate *= 0.75;
        break;
    }
    final maxEstimate = (originalBytes * 2.5).round();
    return estimate.round().clamp(512, maxEstimate);
  }
  String get estimatedOutputSizeLabel {
    final bytes = estimatedOutputBytes;
    if (bytes <= 0) return '-';
    return '~${_formatBytes(bytes)}';
  }
  String get fitModeLabel {
    switch (fitMode.value) {
      case ResizeFitMode.crop:
        return 'Crop';
      case ResizeFitMode.fit:
        return 'Fit';
      case ResizeFitMode.stretch:
        return 'Stretch';
    }
  }
  int _clampPixel(int value) => value.clamp(1, _maxPixel);
  ({int w, int h}) _scaleToMaxEdge(int maxEdge) {
    if (originalWidth >= originalHeight) {
      return (
        w: maxEdge,
        h: (originalHeight * maxEdge / originalWidth).round(),
      );
    }
    return (
      w: (originalWidth * maxEdge / originalHeight).round(),
      h: maxEdge,
    );
  }
  ({int w, int h}) _scaleByPercent(int percent) {
    return (
      w: (originalWidth * percent / 100).round(),
      h: (originalHeight * percent / 100).round(),
    );
  }
  void _computeScenarioRecommendation() {
    final maxSide = math.max(originalWidth, originalHeight);
    final aspect = originalWidth / originalHeight;
    if (maxSide > 2500) {
      final size = _scaleToMaxEdge(1920);
      _setSizeRecommendation(
        'Large Image',
        'Downscale to ${size.w} × ${size.h} to save storage space',
        size.w,
        size.h,
      );
      return;
    }
    if (aspect >= 0.92 && aspect <= 1.08) {
      final preset = maxSide > 1080
          ? ('Social Post', 1080, 1080)
          : ('Profile Photo', 640, 640);
      _setPresetRecommendation(
        preset,
        'Square image fits profile or social post sizes',
      );
      return;
    }
    if (aspect < 0.85) {
      final preset =
          aspect < 0.6 ? ('TikTok / Reels', 1080, 1920) : ('Instagram Portrait', 1080, 1350);
      _setPresetRecommendation(
        preset,
        'Portrait layout matches vertical social formats',
      );
      return;
    }
    if (aspect > 1.5) {
      _setPresetRecommendation(
        ('YouTube Thumbnail', 1280, 720),
        'Wide image suits video thumbnail dimensions',
      );
      return;
    }
    if (maxSide > 1500) {
      final size = _scaleByPercent(75);
      _setSizeRecommendation(
        'High Resolution',
        'Scale to ${size.w} × ${size.h} keeps detail while reducing size',
        size.w,
        size.h,
      );
      return;
    }
    recommendedTitle.value = '';
    recommendedReason.value = '';
  }
  void _setPresetRecommendation(
    (String, int, int) preset,
    String reason,
  ) {
    recommendedTitle.value = preset.$1;
    recommendedReason.value = reason;
    recommendedPresetName.value = preset.$1;
    recommendedPresetW.value = preset.$2;
    recommendedPresetH.value = preset.$3;
  }
  void _setSizeRecommendation(String title, String reason, int w, int h) {
    recommendedTitle.value = title;
    recommendedReason.value = reason;
    recommendedPresetName.value = null;
    recommendedPresetW.value = w;
    recommendedPresetH.value = h;
  }
  void onApplyRecommendation() {
    if (recommendedTitle.value.isEmpty) return;
    if (recommendedPresetName.value != null) {
      onPresetTap(
        recommendedPresetName.value!,
        recommendedPresetW.value,
        recommendedPresetH.value,
        autoCrop: true,
      );
    } else {
      widthText.value = '${recommendedPresetW.value}';
      heightText.value = '${recommendedPresetH.value}';
      selectedPreset.value = null;
      isLocked.value = true;
    }
    recommendationApplied.value = true;
    update();
  }
  void onDismissRecommendation() {
    recommendationApplied.value = true;
    update();
  }
  void onFitModeChanged(ResizeFitMode mode) {
    if (!aspectRatioDiffers) return;
    fitMode.value = mode;
    update();
  }
  void onLockToggle() {
    isLocked.value = !isLocked.value;
    update();
  }
  void onAlsoCompressChanged(bool value) {
    alsoCompressAfter.value = value;
  }
  void onWidthChanged(String v) {
    if (originalWidth == 0) return;
    widthText.value = v;
    final w = int.tryParse(v);
    if (w == null || w <= 0) {
      selectedPreset.value = null;
      update();
      return;
    }
    if (isLocked.value) {
      final ratio = originalHeight / originalWidth;
      heightText.value = (w * ratio).round().toString();
    }
    selectedPreset.value = null;
    update();
  }
  void onHeightChanged(String v) {
    if (originalHeight == 0) return;
    heightText.value = v;
    final h = int.tryParse(v);
    if (h == null || h <= 0) {
      selectedPreset.value = null;
      update();
      return;
    }
    if (isLocked.value) {
      final ratio = originalWidth / originalHeight;
      widthText.value = (h * ratio).round().toString();
    }
    selectedPreset.value = null;
    update();
  }
  void onResetTap() {
    widthText.value = '$originalWidth';
    heightText.value = '$originalHeight';
    selectedPreset.value = null;
    update();
  }
  void onSwapTap() {
    final tmp = widthText.value;
    widthText.value = heightText.value;
    heightText.value = tmp;
    selectedPreset.value = null;
    update();
  }
  void onOriginalRatioTap() {
    if (originalWidth == 0 || originalHeight == 0) return;
    final w = int.tryParse(widthText.value) ?? originalWidth;
    final ratio = originalHeight / originalWidth;
    heightText.value = (w * ratio).round().toString();
    selectedPreset.value = null;
    update();
  }
  void onPresetTap(String name, int w, int h, {bool autoCrop = false}) {
    widthText.value = '$w';
    heightText.value = '$h';
    selectedPreset.value = name;
    isLocked.value = false;
    if (autoCrop || _presetAspectDiffers(w, h)) {
      fitMode.value = ResizeFitMode.crop;
    }
    update();
  }
  bool _presetAspectDiffers(int w, int h) {
    if (originalWidth == 0 || originalHeight == 0) return false;
    final srcAspect = originalWidth / originalHeight;
    final outAspect = w / h;
    return (srcAspect - outAspect).abs() > 0.02;
  }
  ({String ext, CompressFormat? format}) _resolveOutputFormat() {
    switch (imageFormat) {
      case 'png':
        return (ext: 'png', format: null);
      case 'webp':
        return (ext: 'webp', format: CompressFormat.webp);
      case 'heic':
      case 'heif':
        return (ext: 'heic', format: CompressFormat.heic);
      default:
        return (ext: 'jpg', format: null);
    }
  }
  img.Image _centerCropToAspect(img.Image src, double targetAspect) {
    final srcAspect = src.width / src.height;
    late int cropW, cropH, x, y;
    if (srcAspect > targetAspect) {
      cropH = src.height;
      cropW = (cropH * targetAspect).round().clamp(1, src.width);
      x = (src.width - cropW) ~/ 2;
      y = 0;
    } else {
      cropW = src.width;
      cropH = (cropW / targetAspect).round().clamp(1, src.height);
      x = 0;
      y = (src.height - cropH) ~/ 2;
    }
    return img.copyCrop(src, x: x, y: y, width: cropW, height: cropH);
  }
  img.Image _fitToCanvas(img.Image src, int w, int h) {
    final scale = math.min(w / src.width, h / src.height);
    final newW = (src.width * scale).round().clamp(1, w);
    final newH = (src.height * scale).round().clamp(1, h);
    final resized = img.copyResize(src, width: newW, height: newH);
    final useTransparent = imageFormat == 'png' && _hasAlpha;
    final bg = useTransparent
        ? img.ColorRgba8(0, 0, 0, 0)
        : img.ColorRgba8(255, 255, 255, 255);
    return img.copyExpandCanvas(
      resized,
      newWidth: w,
      newHeight: h,
      backgroundColor: bg,
      position: img.ExpandCanvasPosition.center,
    );
  }
  img.Image _transformImage(img.Image decoded, int w, int h) {
    switch (fitMode.value) {
      case ResizeFitMode.crop:
        if (aspectRatioDiffers) {
          final cropped = _centerCropToAspect(decoded, w / h);
          return img.copyResize(cropped, width: w, height: h);
        }
        return img.copyResize(decoded, width: w, height: h);
      case ResizeFitMode.fit:
        if (aspectRatioDiffers) {
          return _fitToCanvas(decoded, w, h);
        }
        return img.copyResize(decoded, width: w, height: h);
      case ResizeFitMode.stretch:
        return img.copyResize(decoded, width: w, height: h);
    }
  }
  Future<String?> _encodeImage(img.Image image, String outPath) async {
    final output = _resolveOutputFormat();
    if (output.format == null) {
      final encoded = output.ext == 'png'
          ? Uint8List.fromList(img.encodePng(image))
          : Uint8List.fromList(img.encodeJpg(image, quality: 92));
      await File(outPath).writeAsBytes(encoded);
      return outPath;
    }
    final dir = await getTemporaryDirectory();
    final tempPath =
        '${dir.path}/resize_temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(tempPath).writeAsBytes(
      Uint8List.fromList(img.encodeJpg(image, quality: 92)),
    );
    final attempts = output.format == CompressFormat.heic
        ? [CompressFormat.heic, CompressFormat.jpeg]
        : [output.format!];
    for (final i in List.generate(attempts.length, (index) => index)) {
      final format = attempts[i];
      final ext = format == CompressFormat.heic
          ? 'heic'
          : format == CompressFormat.webp
              ? 'webp'
              : 'jpg';
      final targetPath = i == 0
          ? outPath
          : '${p.withoutExtension(outPath)}.$ext';
      final result = await FlutterImageCompress.compressAndGetFile(
        tempPath,
        targetPath,
        format: format,
        quality: 92,
      );
      if (result != null && await File(result.path).exists()) {
        try {
          await File(tempPath).delete();
        } catch (_) {}
        return result.path;
      }
    }
    try {
      await File(tempPath).delete();
    } catch (_) {}
    return null;
  }
  Future<String?> _resizeToExact(String srcPath, String outPath, int w, int h) async {
    final bytes = await File(srcPath).readAsBytes();
    var decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    decoded = img.bakeOrientation(decoded);
    final transformed = _transformImage(decoded, w, h);
    return _encodeImage(transformed, outPath);
  }
  Future<void> onProcessAndSave() async {
    if (isProcessing.value || !hasImage) {
      if (!hasImage) errorToast('Please select an image first');
      return;
    }
    final w = outputWidth;
    final h = outputHeight;
    if (w <= 0 || h <= 0 || w > _maxPixel || h > _maxPixel) {
      errorToast('Please enter valid pixel values (1–$_maxPixel)');
      return;
    }
    final sameSize = w == originalWidth && h == originalHeight;
    final sameVisual = sameSize &&
        (fitMode.value == ResizeFitMode.stretch || !aspectRatioDiffers);
    if (sameVisual) {
      errorToast('Output size is same as original');
      return;
    }
    try {
      isProcessing.value = true;
      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final output = _resolveOutputFormat();
      final outPath = '${dir.path}/resize_$ts.${output.ext}';
      final resultPath = await _resizeToExact(imagePath, outPath, w, h);
      if (resultPath == null || !await File(resultPath).exists()) {
        errorToast('Resize failed');
        return;
      }
      if (alsoCompressAfter.value) {
        Get.offNamed('/compress/image', arguments: {
          'path': resultPath,
          'mode': 'smart',
        });
        return;
      }
      final outputBytes = await File(resultPath).length();
      Get.toNamed('/result', arguments: {
        'feature': 'Resize',
        'inputPath': imagePath,
        'outputPath': resultPath,
        'inputBytes': originalBytes,
        'outputBytes': outputBytes,
        'inputWidth': originalWidth,
        'inputHeight': originalHeight,
        'outputWidth': w,
        'outputHeight': h,
      });
    } catch (e) {
      errorToast('Resize failed: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '-';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
