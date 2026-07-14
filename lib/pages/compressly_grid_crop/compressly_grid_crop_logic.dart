import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../utils/compressly_history_helper.dart';
import '../../utils/index.dart';
import '../../utils/user_preferences.dart';
class GridCropPreset {
  final String id;
  final String label;
  final int direction;
  final int grid;
  final String hint;
  const GridCropPreset({
    required this.id,
    required this.label,
    required this.direction,
    required this.grid,
    required this.hint,
  });
}
class CropRegion {
  final int canvasW;
  final int canvasH;
  final int offsetX;
  final int offsetY;
  const CropRegion({
    required this.canvasW,
    required this.canvasH,
    required this.offsetX,
    required this.offsetY,
  });
  bool get isValid => canvasW > 0 && canvasH > 0;
}
class CompresslyGridCropLogic extends GetxController {
  static const presets = <GridCropPreset>[
    GridCropPreset(
      id: 'instagram',
      label: 'Instagram',
      direction: 0,
      grid: 0,
      hint: '3×3 grid · 9 equal tiles',
    ),
    GridCropPreset(
      id: 'collage',
      label: 'Collage',
      direction: 0,
      grid: 1,
      hint: '3×2 grid · 6 equal tiles',
    ),
    GridCropPreset(
      id: 'general',
      label: '2×2',
      direction: 0,
      grid: 2,
      hint: '4 tiles · balanced layout',
    ),
    GridCropPreset(
      id: 'carousel',
      label: 'Carousel',
      direction: 0,
      grid: 3,
      hint: '3 vertical strips · swipe post',
    ),
    GridCropPreset(
      id: 'panorama',
      label: 'Panorama',
      direction: 1,
      grid: 3,
      hint: '3 horizontal strips · wide layout',
    ),
  ];
  final selectedDirection = 0.obs;
  final selectedGrid = 0.obs;
  final selectedPresetId = RxnString();
  final selectedTileIndex = RxnInt();
  final isProcessing = false.obs;
  final isLoadingImage = false.obs;
  final _picker = ImagePicker();
  String imagePath = '';
  int imageWidth = 0;
  int imageHeight = 0;
  int imageBytes = 0;
  @override
  void onInit() {
    super.onInit();
    _loadLastSettings();
    final args = Get.arguments as Map<String, dynamic>?;
    final path = args?['path'] as String? ?? '';
    if (path.isNotEmpty && File(path).existsSync()) {
      imagePath = path;
      _loadImageInfo();
    }
  }
  @override
  void onReady() {
    super.onReady();
    if (!canStartCrop) {
      onPickImage();
    }
  }
  Future<void> onPickImage() async {
    if (isLoadingImage.value || isProcessing.value) return;
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;
      await _setImagePath(file.path);
    } catch (_) {
      errorToast('Failed to pick image');
    }
  }
  Future<void> _setImagePath(String path) async {
    if (path.isEmpty || !File(path).existsSync()) {
      errorToast('Image file not found');
      return;
    }
    isLoadingImage.value = true;
    imagePath = path;
    imageWidth = 0;
    imageHeight = 0;
    imageBytes = 0;
    _resetSelectedTile();
    try {
      imageBytes = await File(imagePath).length();
      final source = await _loadSourceImage(imagePath);
      if (source == null) {
        imagePath = '';
        errorToast('Failed to load image');
        return;
      }
      imageWidth = source.width;
      imageHeight = source.height;
      update();
    } catch (_) {
      imagePath = '';
      errorToast('Failed to load image');
    } finally {
      isLoadingImage.value = false;
    }
  }
  Future<void> _loadLastSettings() async {
    try {
      final saved = await UserPreferences.instance.getGridCropSettings();
      if (saved == null) return;
      selectedDirection.value = saved.direction;
      selectedGrid.value = saved.grid;
      final presetId = saved.presetId;
      if (presetId != null && presets.any((preset) => preset.id == presetId)) {
        selectedPresetId.value = presetId;
      }
    } catch (_) {}
  }
  Future<void> _persistSettings() async {
    try {
      await UserPreferences.instance.saveGridCropSettings(
        direction: selectedDirection.value,
        grid: selectedGrid.value,
        presetId: selectedPresetId.value,
      );
    } catch (_) {}
  }
  void _resetSelectedTile() {
    selectedTileIndex.value = null;
  }
  Future<void> _loadImageInfo() async {
    if (imagePath.isEmpty || !File(imagePath).existsSync()) return;
    isLoadingImage.value = true;
    try {
      imageBytes = await File(imagePath).length();
      final source = await _loadSourceImage(imagePath);
      if (source == null) {
        imagePath = '';
        errorToast('Failed to load image');
        return;
      }
      imageWidth = source.width;
      imageHeight = source.height;
      update();
    } catch (_) {
      imagePath = '';
      errorToast('Failed to load image');
    } finally {
      isLoadingImage.value = false;
    }
  }
  void onDirectionTap(int index) {
    if (selectedDirection.value == index) return;
    selectedDirection.value = index;
    selectedPresetId.value = null;
    _resetSelectedTile();
    _persistSettings();
  }
  void onGridTap(int index) {
    if (selectedGrid.value == index) return;
    selectedGrid.value = index;
    selectedPresetId.value = null;
    _resetSelectedTile();
    _persistSettings();
  }
  void onPresetTap(String presetId) {
    for (final preset in presets) {
      if (preset.id != presetId) continue;
      selectedDirection.value = preset.direction;
      selectedGrid.value = preset.grid;
      selectedPresetId.value = preset.id;
      _resetSelectedTile();
      _persistSettings();
      return;
    }
  }
  void onTileTap(int index) {
    if (index < 1 || index > tileCount) return;
    selectedTileIndex.value = selectedTileIndex.value == index ? null : index;
  }
  bool get canStartCrop =>
      imagePath.isNotEmpty &&
      File(imagePath).existsSync() &&
      imageWidth > 0 &&
      imageHeight > 0;
  int get tileCount {
    switch (selectedGrid.value) {
      case 0:
        return 9;
      case 1:
        return 6;
      case 2:
        return 4;
      case 3:
        return 3;
      default:
        return 9;
    }
  }
  (int cols, int rows) get gridShape {
    switch (selectedGrid.value) {
      case 0:
        return (3, 3);
      case 1:
        return (3, 2);
      case 2:
        return (2, 2);
      case 3:
        return selectedDirection.value == 0 ? (3, 1) : (1, 3);
      default:
        return (3, 3);
    }
  }
  CropRegion get cropRegion {
    if (!canStartCrop) {
      return const CropRegion(canvasW: 0, canvasH: 0, offsetX: 0, offsetY: 0);
    }
    final (cols, rows) = gridShape;
    return _computeCropRegion(imageWidth, imageHeight, cols, rows);
  }
  String get imageSizeLabel {
    if (imageBytes == 0) return '-';
    if (imageBytes < 1024 * 1024) {
      return '${(imageBytes / 1024).toStringAsFixed(2)} KB';
    }
    return '${(imageBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
  String get dimensionLabel =>
      imageWidth > 0 ? '$imageWidth × $imageHeight' : '-';
  bool get isLowResolution {
    if (!canStartCrop) return false;
    final region = cropRegion;
    if (!region.isValid) return false;
    final (cols, rows) = gridShape;
    final tileW = region.canvasW / cols;
    final tileH = region.canvasH / rows;
    return tileW < 300 || tileH < 300;
  }
  int get tileWidthPx {
    if (!canStartCrop) return 0;
    final (cols, _) = gridShape;
    return imageWidth ~/ cols;
  }
  int get tileHeightPx {
    if (!canStartCrop) return 0;
    final (_, rows) = gridShape;
    return imageHeight ~/ rows;
  }
  String get tileSizeLabel {
    if (tileWidthPx <= 0 || tileHeightPx <= 0) return '-';
    return '$tileWidthPx × $tileHeightPx px';
  }
  String get estimatedTileSizeLabel {
    if (!canStartCrop || tileCount <= 0 || imageBytes <= 0) return '-';
    final perTile = imageBytes / tileCount;
    if (perTile < 1024) {
      return '~${perTile.toStringAsFixed(0)} B per tile';
    }
    if (perTile < 1024 * 1024) {
      return '~${(perTile / 1024).toStringAsFixed(2)} KB per tile';
    }
    return '~${(perTile / (1024 * 1024)).toStringAsFixed(2)} MB per tile';
  }
  String get tileQualityHint {
    if (tileWidthPx <= 0 || tileHeightPx <= 0) return '';
    final minSide = tileWidthPx < tileHeightPx ? tileWidthPx : tileHeightPx;
    if (minSide < 720) {
      return 'Below 720px — may look soft on large screens';
    }
    if (minSide < 1080) {
      return 'Good for social feeds and stories';
    }
    return 'High quality — great for Instagram grid';
  }
  String get activePresetHint {
    final presetId = selectedPresetId.value;
    if (presetId == null) return '';
    for (final preset in presets) {
      if (preset.id == presetId) return preset.hint;
    }
    return '';
  }
  String get selectedTileLabel {
    final index = selectedTileIndex.value;
    if (index == null) {
      return 'Each tile: $tileSizeLabel';
    }
    return 'Tile #$index · $tileSizeLabel';
  }
  Future<void> onStartCrop() async {
    if (isProcessing.value) return;
    if (!canStartCrop) {
      errorToast('No valid image selected');
      return;
    }
    try {
      isProcessing.value = true;
      final dir = await getTemporaryDirectory();
      final basename = p.basenameWithoutExtension(imagePath);
      final outExt = _resolveOutputExt();
      final source = await _loadSourceImage(imagePath);
      if (source == null) {
        errorToast('Failed to load image');
        return;
      }
      final (cols, rows) = gridShape;
      final outputPaths = <String>[];
      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          final index = r * cols + c + 1;
          final srcX = _tileOffset(c, cols, source.width);
          final srcY = _tileOffset(r, rows, source.height);
          final tileW = _tileSize(c, cols, source.width);
          final tileH = _tileSize(r, rows, source.height);
          if (tileW <= 0 || tileH <= 0) continue;
          final tile = img.copyCrop(
            source,
            x: srcX,
            y: srcY,
            width: tileW,
            height: tileH,
          );
          final encoded = await _encodeTile(tile, outExt);
          if (encoded == null) continue;
          final outPath = '${dir.path}/${basename}_$index$outExt';
          await File(outPath).writeAsBytes(encoded);
          outputPaths.add(outPath);
        }
      }
      if (outputPaths.isEmpty) {
        errorToast('Grid crop failed');
        return;
      }
      await CompresslyHistoryHelper.saveBatch(
        feature: 'Grid Crop',
        items: outputPaths
            .map((path) => (inputPath: imagePath, outputPath: path))
            .toList(),
      );
      Get.toNamed(
        '/tools/grid-crop/result',
        arguments: {
          'outputPaths': outputPaths,
          'count': outputPaths.length,
        },
      );
    } catch (e) {
      errorToast('Grid crop failed: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  static CropRegion _computeCropRegion(
    int srcW,
    int srcH,
    int cols,
    int rows,
  ) {
    return CropRegion(
      canvasW: srcW,
      canvasH: srcH,
      offsetX: 0,
      offsetY: 0,
    );
  }
  static int _tileOffset(int index, int total, int imageSize) {
    final base = imageSize ~/ total;
    final extra = imageSize % total;
    return index * base + (index < extra ? index : extra);
  }
  static int _tileSize(int index, int total, int imageSize) {
    final base = imageSize ~/ total;
    final extra = imageSize % total;
    return base + (index < extra ? 1 : 0);
  }
  String _resolveOutputExt() {
    final ext = p.extension(imagePath).toLowerCase();
    if (ext.isEmpty) return '.jpg';
    return ext;
  }
  Future<img.Image?> _loadSourceImage(String path) async {
    final bytes = await File(path).readAsBytes();
    var decoded = img.decodeImage(bytes);
    if (decoded != null) {
      return img.bakeOrientation(decoded);
    }
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final uiImage = frame.image;
    try {
      final byteData = await uiImage.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) return null;
      return img.Image.fromBytes(
        width: uiImage.width,
        height: uiImage.height,
        bytes: byteData.buffer,
        numChannels: 4,
      );
    } finally {
      uiImage.dispose();
    }
  }
  Future<Uint8List?> _encodeTile(img.Image tile, String outExt) async {
    switch (outExt) {
      case '.png':
        return Uint8List.fromList(img.encodePng(tile));
      case '.webp':
        return _compressTile(tile, CompressFormat.webp);
      case '.heic':
      case '.heif':
        return _compressTile(tile, CompressFormat.heic);
      default:
        return Uint8List.fromList(img.encodeJpg(tile, quality: 92));
    }
  }
  Future<Uint8List?> _compressTile(
    img.Image tile,
    CompressFormat format,
  ) async {
    final dir = await getTemporaryDirectory();
    final tempJpg =
        '${dir.path}/grid_tile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(tempJpg).writeAsBytes(img.encodeJpg(tile, quality: 92));
    final outPath = '$tempJpg.out';
    final result = await FlutterImageCompress.compressAndGetFile(
      tempJpg,
      outPath,
      format: format,
      quality: 92,
    );
    try {
      await File(tempJpg).delete();
    } catch (_) {}
    if (result == null) {
      return Uint8List.fromList(img.encodeJpg(tile, quality: 92));
    }
    final bytes = await File(result.path).readAsBytes();
    try {
      await File(result.path).delete();
    } catch (_) {}
    return bytes;
  }
}
