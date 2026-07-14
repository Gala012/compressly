import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../utils/index.dart';
class FileItem {
  final String path;
  final String name;
  final int bytes;
  final String format;
  final bool hasAlpha;
  FileItem({
    required this.path,
    required this.name,
    required this.bytes,
    required this.format,
    this.hasAlpha = false,
  });
}
class ConvertedResult {
  final String inputPath;
  final String outputPath;
  final int inputBytes;
  final int outputBytes;
  final bool heicFallbackToJpeg;
  ConvertedResult({
    required this.inputPath,
    required this.outputPath,
    required this.inputBytes,
    required this.outputBytes,
    this.heicFallbackToJpeg = false,
  });
}
class CompressTargetResult {
  final XFile file;
  final bool heicFallbackToJpeg;
  CompressTargetResult({
    required this.file,
    this.heicFallbackToJpeg = false,
  });
}
class CompresslyFormatConvertLogic extends GetxController {
  final fileList = <FileItem>[].obs;
  final selectedFormat = 0.obs;
  final selectedQuality = 1.obs;
  final isProcessing = false.obs;
  final convertProgress = ''.obs;
  final isEstimating = false.obs;
  final estimateAvailable = false.obs;
  final estimatedOutputBytes = 0.obs;
  final recommendedFormat = (-1).obs;
  final recommendationReason = ''.obs;
  final _picker = ImagePicker();
  int _estimateGeneration = 0;
  String? _estimateTempPath;
  static const _formats = ['HEIC', 'JPEG', 'PNG'];
  static const _supportedExts = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
    'heif',
    'avif',
  };
  static const _alphaExts = {'png', 'webp'};
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    final path = args?['path'] as String?;
    if (path != null && path.isNotEmpty) {
      _addFileFromPath(path).then((_) => _onSettingsChanged());
    }
    ever(selectedFormat, (_) => _onSettingsChanged());
    ever(selectedQuality, (_) => _onSettingsChanged());
  }
  @override
  void onClose() {
    _cleanupEstimateFile();
    super.onClose();
  }
  bool get showQualityOptions => selectedFormat.value != 2;
  bool get showRecommendation =>
      fileList.isNotEmpty &&
      recommendedFormat.value >= 0 &&
      selectedFormat.value != recommendedFormat.value;
  String get conversionSummaryLabel {
    if (fileList.isEmpty) return '';
    final target = selectedFormatName;
    if (fileList.length == 1) {
      return '${fileList[0].format} → $target';
    }
    final formats = fileList.map((f) => f.format).toSet();
    if (formats.length == 1) {
      return '${formats.first} × ${fileList.length} → $target';
    }
    return '${fileList.length} mixed → $target';
  }
  String get estimatedSizeLabel {
    if (!estimateAvailable.value || estimatedOutputBytes.value <= 0) {
      return '-';
    }
    return _formatBytes(estimatedOutputBytes.value);
  }
  String get estimatedSavingLabel {
    if (!estimateAvailable.value || fileList.isEmpty) return '';
    final input = fileList.first.bytes;
    final output = estimatedOutputBytes.value;
    if (input <= 0) return '';
    if (output >= input) {
      final increase = ((output - input) / input * 100).round();
      return 'May increase ~$increase% (sample)';
    }
    final saved = ((input - output) / input * 100).round();
    return 'Est. save ~$saved% (sample)';
  }
  String get recommendedFormatLabel =>
      recommendedFormat.value >= 0 ? _formats[recommendedFormat.value] : '';
  void onApplyRecommendation() {
    if (recommendedFormat.value < 0) return;
    selectedFormat.value = recommendedFormat.value;
  }
  void _onSettingsChanged() {
    _updateRecommendation();
    _runSizeEstimate();
  }
  String get selectedFormatName => _formats[selectedFormat.value];
  int get qualityValue {
    switch (selectedQuality.value) {
      case 0:
        return 90;
      case 2:
        return 60;
      default:
        return 80;
    }
  }
  bool isCurrentFormat(int index) {
    if (fileList.isEmpty) return false;
    if (fileList.length == 1) {
      return fileList[0].format.toUpperCase() == _formats[index];
    }
    return false;
  }
  bool get showTransparentWarning {
    if (selectedFormat.value != 1) return false;
    return fileList.any(
      (f) =>
          f.hasAlpha ||
          f.format == 'PNG' ||
          f.format == 'WEBP',
    );
  }
  bool get hasConvertibleFiles => fileList.any(
        (f) => f.format.toUpperCase() != selectedFormatName,
      );
  bool get canStart => fileList.isNotEmpty && hasConvertibleFiles;
  bool get isAllSameFormat {
    if (fileList.isEmpty) return true;
    return fileList.every(
      (f) => f.format.toUpperCase() == selectedFormatName,
    );
  }
  String get totalSizeLabel {
    final total = fileList.fold<int>(0, (sum, f) => sum + f.bytes);
    if (total == 0) return '';
    if (total < 1024 * 1024) {
      return '${(total / 1024).toStringAsFixed(2)} KB';
    }
    return '${(total / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
  String get formatDescription {
    switch (selectedFormat.value) {
      case 0:
        return 'HEIC is Apple\'s efficient format, offering great quality at smaller sizes. Best for iOS/macOS native sharing.';
      case 1:
        return 'JPEG is the most widely compatible format. No transparency support; transparent areas will be filled with white.';
      case 2:
        return 'PNG is lossless and supports transparency. Best for images that need perfect quality or have transparent areas.';
      default:
        return '';
    }
  }
  String get formatTitle => 'About ${_formats[selectedFormat.value]}';
  Future<void> onAddFiles() async {
    try {
      final files = await _picker.pickMultiImage();
      if (files.isEmpty) return;
      var added = 0;
      for (final f in files) {
        if (await _addFileFromPath(f.path)) added++;
      }
      if (added == 0) {
        errorToast('No supported images were added');
        return;
      }
      _autoSelectTargetFormat();
      _onSettingsChanged();
    } catch (e) {
      errorToast('Failed to pick images');
    }
  }
  void onRemoveFile(int index) {
    if (index >= 0 && index < fileList.length) {
      fileList.removeAt(index);
      _onSettingsChanged();
    }
  }
  Future<void> onStartConvert() async {
    if (!canStart || isProcessing.value) return;
    final convertible = fileList
        .where((f) => f.format.toUpperCase() != selectedFormatName)
        .toList();
    if (convertible.isEmpty) {
      errorToast('All images are already in $selectedFormatName format');
      return;
    }
    isProcessing.value = true;
    convertProgress.value = '';
    final preparedPaths = <String>[];
    try {
      final dir = await getApplicationDocumentsDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final results = <ConvertedResult>[];
      for (int i = 0; i < convertible.length; i++) {
        convertProgress.value =
            'Converting ${i + 1}/${convertible.length}...';
        final item = convertible[i];
        final result = await _convertOne(
          item: item,
          index: i,
          outDir: dir.path,
          ts: ts,
          preparedPaths: preparedPaths,
        );
        if (result != null) results.add(result);
      }
      if (results.isEmpty) {
        errorToast('Conversion failed');
        return;
      }
      if (results.any((r) => r.heicFallbackToJpeg)) {
        errorToast('HEIC encoding unavailable, saved as JPEG instead');
      }
      Get.toNamed('/result', arguments: {
        'feature': 'Format Convert',
        'batchResults': results
            .map(
              (r) => {
                'inputPath': r.inputPath,
                'outputPath': r.outputPath,
                'inputBytes': r.inputBytes,
                'outputBytes': r.outputBytes,
                'name': p.basename(r.inputPath),
              },
            )
            .toList(),
      });
    } catch (e) {
      errorToast('Conversion failed');
    } finally {
      isProcessing.value = false;
      convertProgress.value = '';
      _cleanupPreparedFiles(preparedPaths);
    }
  }
  Future<bool> _addFileFromPath(String path) async {
    try {
      if (fileList.any((f) => f.path == path)) return false;
      final file = File(path);
      if (!await file.exists()) {
        errorToast('Image file not found');
        return false;
      }
      final ext = p.extension(path).toLowerCase().replaceAll('.', '');
      if (!_supportedExts.contains(ext)) {
        errorToast('Unsupported format. Supported: JPEG, PNG, HEIC, WebP');
        return false;
      }
      final bytes = await file.length();
      final format = _normalizeFormat(ext);
      final hasAlpha = await _detectAlpha(path, ext);
      fileList.add(FileItem(
        path: path,
        name: p.basename(path),
        bytes: bytes,
        format: format,
        hasAlpha: hasAlpha,
      ));
      return true;
    } catch (e) {
      errorToast('Failed to add image');
      return false;
    }
  }
  void _autoSelectTargetFormat() {
    if (fileList.length != 1) return;
    final src = fileList[0].format.toUpperCase();
    if (src != selectedFormatName) return;
    final others =
        _formats.where((f) => f.toUpperCase() != src).toList();
    if (others.isEmpty) return;
    selectedFormat.value = _formats.indexOf(others.first);
  }
  void _updateRecommendation() {
    if (fileList.isEmpty) {
      recommendedFormat.value = -1;
      recommendationReason.value = '';
      return;
    }
    final hasTransparent = fileList.any((f) => f.hasAlpha);
    final allHeic = fileList.every(
      (f) => f.format == 'HEIC' || f.format == 'HEIF',
    );
    final allJpeg = fileList.every((f) => f.format == 'JPEG');
    final totalBytes = fileList.fold<int>(0, (sum, f) => sum + f.bytes);
    if (hasTransparent) {
      recommendedFormat.value = 2;
      recommendationReason.value = 'Preserve transparency in PNG';
      return;
    }
    if (allHeic) {
      recommendedFormat.value = 1;
      recommendationReason.value = 'Best compatibility for sharing';
      return;
    }
    if (allJpeg && totalBytes > 500 * 1024) {
      recommendedFormat.value = 0;
      recommendationReason.value = 'Smallest size on iOS devices';
      return;
    }
    recommendedFormat.value = 1;
    recommendationReason.value = 'Works on all platforms';
  }
  Future<void> _runSizeEstimate() async {
    if (fileList.isEmpty || isAllSameFormat) {
      estimateAvailable.value = false;
      estimatedOutputBytes.value = 0;
      _cleanupEstimateFile();
      return;
    }
    final sample = fileList.firstWhere(
      (f) => f.format.toUpperCase() != selectedFormatName,
      orElse: () => fileList.first,
    );
    final generation = ++_estimateGeneration;
    isEstimating.value = true;
    try {
      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      _cleanupEstimateFile();
      final preparedPaths = <String>[];
      final inputCandidates = await _resolveInputCandidates(
        sample.path,
        preparedPaths,
      );
      CompressTargetResult? result;
      for (final input in inputCandidates) {
        result = await _compressToTarget(
          inputPath: input,
          outputBase: '${dir.path}/convert_estimate_$ts',
          quality: selectedFormat.value == 2 ? 100 : qualityValue,
        );
        if (result != null) break;
      }
      _cleanupPreparedFiles(preparedPaths);
      if (generation != _estimateGeneration) return;
      if (result == null) {
        estimateAvailable.value = false;
        estimatedOutputBytes.value = 0;
        return;
      }
      final bytes = await File(result.file.path).length();
      _estimateTempPath = result.file.path;
      estimatedOutputBytes.value = bytes;
      estimateAvailable.value = true;
    } catch (_) {
      if (generation != _estimateGeneration) return;
      estimateAvailable.value = false;
      estimatedOutputBytes.value = 0;
    } finally {
      if (generation == _estimateGeneration) {
        isEstimating.value = false;
      }
    }
  }
  void _cleanupEstimateFile() {
    final path = _estimateTempPath;
    if (path != null) {
      try {
        final file = File(path);
        if (file.existsSync()) file.deleteSync();
      } catch (_) {}
      _estimateTempPath = null;
    }
  }
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
  String _normalizeFormat(String ext) {
    final upper = ext.toUpperCase();
    if (upper == 'JPG' || upper == 'JPEG') return 'JPEG';
    if (upper == 'HEIF') return 'HEIC';
    return upper;
  }
  Future<bool> _detectAlpha(String path, String ext) async {
    if (!_alphaExts.contains(ext)) return false;
    try {
      final bytes = await File(path).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null || !decoded.hasAlpha) return false;
      return _hasTransparentPixels(decoded);
    } catch (_) {
      return false;
    }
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
  Future<String> _prepareInput(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return path;
      final baked = img.bakeOrientation(decoded);
      final dir = await getTemporaryDirectory();
      final prepared =
          '${dir.path}/prep_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(prepared).writeAsBytes(
        Uint8List.fromList(img.encodeJpg(baked, quality: 95)),
      );
      return prepared;
    } catch (_) {
      return path;
    }
  }
  void _cleanupPreparedFiles(List<String> paths) {
    for (final path in paths) {
      try {
        final file = File(path);
        if (file.existsSync()) file.deleteSync();
      } catch (_) {}
    }
  }
  Future<ConvertedResult?> _convertOne({
    required FileItem item,
    required int index,
    required String outDir,
    required int ts,
    required List<String> preparedPaths,
  }) async {
    final quality = selectedFormat.value == 2 ? 100 : qualityValue;
    final outBase = '$outDir/convert_${ts}_$index';
    final inputCandidates = await _resolveInputCandidates(
      item.path,
      preparedPaths,
    );
    CompressTargetResult? compressResult;
    for (final input in inputCandidates) {
      compressResult = await _compressToTarget(
        inputPath: input,
        outputBase: outBase,
        quality: quality,
      );
      if (compressResult != null) break;
    }
    if (compressResult == null) return null;
    final outputBytes = await File(compressResult.file.path).length();
    return ConvertedResult(
      inputPath: item.path,
      outputPath: compressResult.file.path,
      inputBytes: item.bytes,
      outputBytes: outputBytes,
      heicFallbackToJpeg: compressResult.heicFallbackToJpeg,
    );
  }
  Future<List<String>> _resolveInputCandidates(
    String originalPath,
    List<String> preparedPaths,
  ) async {
    if (selectedFormat.value != 0) {
      return [originalPath];
    }
    final ext = p.extension(originalPath).toLowerCase();
    if (ext == '.jpg' || ext == '.jpeg') {
      return [originalPath];
    }
    final prepared = await _prepareInput(originalPath);
    if (prepared != originalPath) {
      preparedPaths.add(prepared);
      return [prepared, originalPath];
    }
    return [originalPath];
  }
  Future<CompressTargetResult?> _compressToTarget({
    required String inputPath,
    required String outputBase,
    required int quality,
  }) async {
    switch (selectedFormat.value) {
      case 0:
        return _compressHeic(
          inputPath: inputPath,
          outputBase: outputBase,
          quality: quality,
        );
      case 1:
        final result = await _compressAs(
          inputPath: inputPath,
          outputPath: outputBase,
          format: CompressFormat.jpeg,
          ext: 'jpg',
          quality: quality,
        );
        if (result == null) return null;
        return CompressTargetResult(file: result);
      case 2:
        final result = await _compressAs(
          inputPath: inputPath,
          outputPath: outputBase,
          format: CompressFormat.png,
          ext: 'png',
          quality: quality,
        );
        if (result == null) return null;
        return CompressTargetResult(file: result);
      default:
        return null;
    }
  }
  Future<CompressTargetResult?> _compressHeic({
    required String inputPath,
    required String outputBase,
    required int quality,
  }) async {
    final heic = await _compressAs(
      inputPath: inputPath,
      outputPath: '${outputBase}_heic',
      format: CompressFormat.heic,
      ext: 'heic',
      quality: quality,
    );
    if (heic != null) {
      return CompressTargetResult(file: heic);
    }
    final jpeg = await _compressAs(
      inputPath: inputPath,
      outputPath: '${outputBase}_jpg',
      format: CompressFormat.jpeg,
      ext: 'jpg',
      quality: quality,
    );
    if (jpeg == null) return null;
    return CompressTargetResult(file: jpeg, heicFallbackToJpeg: true);
  }
  Future<XFile?> _compressAs({
    required String inputPath,
    required String outputPath,
    required CompressFormat format,
    required String ext,
    required int quality,
  }) async {
    try {
      final path = '$outputPath.$ext';
      final result = await FlutterImageCompress.compressAndGetFile(
        inputPath,
        path,
        quality: quality,
        format: format,
        keepExif: false,
      );
      if (result == null || !await File(result.path).exists()) return null;
      return result;
    } catch (_) {
      return null;
    }
  }
}
