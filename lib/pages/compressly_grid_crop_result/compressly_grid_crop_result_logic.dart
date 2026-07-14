import 'dart:io';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/index.dart';
class CompresslyGridCropResultLogic extends GetxController {
  final isSaving = false.obs;
  List<String> outputPaths = [];
  int count = 0;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    outputPaths = List<String>.from(args['outputPaths'] as List? ?? []);
    count = args['count'] as int? ?? outputPaths.length;
  }
  Future<void> onSaveAll() async {
    if (isSaving.value || outputPaths.isEmpty) return;
    try {
      isSaving.value = true;
      int saved = 0;
      for (final path in outputPaths) {
        try {
          final bytes = await File(path).readAsBytes();
          final result = await ImageGallerySaverPlus.saveImage(
            bytes,
            name: 'compressly_grid_${DateTime.now().millisecondsSinceEpoch}_$saved',
          );
          if (result['isSuccess'] == true) saved++;
        } catch (_) {}
      }
      if (saved > 0) {
        successToast('$saved images saved to album');
      } else {
        errorToast('Save failed, check album permissions');
      }
    } catch (e) {
      errorToast('Save failed: $e');
    } finally {
      isSaving.value = false;
    }
  }
  Future<void> onShare() async {
    if (outputPaths.isEmpty) return;
    try {
      final xfiles = outputPaths.map((p) => XFile(p)).toList();
      await SharePlus.instance.share(ShareParams(files: xfiles));
    } catch (e) {
      errorToast('Share failed');
    }
  }
}
