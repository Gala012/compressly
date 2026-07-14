import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import '../../components/compressly_exif_mode_sheet.dart';
import '../../components/compressly_media_type_sheet.dart';
import '../../utils/index.dart';
class CompresslyHomeLogic extends GetxController {
  final _picker = ImagePicker();
  Future<void> onSmartCompressTap() => _pickImageAndGo('smart');
  Future<void> onMaxCompressTap() => _pickImageAndGo('heic');
  Future<void> _pickImageAndGo(String mode) async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;
      Get.toNamed('/compress/image', arguments: {'path': file.path, 'mode': mode});
    } catch (e) {
      errorToast('Failed to pick image');
    }
  }
  Future<void> onResizeTap() async {
    Get.toNamed('/tools/resize');
  }
  Future<void> onGridCropTap() async {
    Get.toNamed('/tools/grid-crop');
  }
  Future<void> onExifTap() async {
    await CompresslyExifModeSheet.show();
  }
  Future<void> onCompressToSizeTap() async {
    await CompresslyMediaTypeSheet.show();
  }
  Future<void> onVideoCompressTap() async {
    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file == null) return;
      final path = file.path;
      if (path.isEmpty) {
        errorToast('Failed to pick video');
        return;
      }
      var ext = p.extension(path).replaceFirst('.', '').toLowerCase();
      if (ext.isEmpty && file.name.isNotEmpty) {
        ext = p.extension(file.name).replaceFirst('.', '').toLowerCase();
      }
      if (ext.isEmpty) ext = 'mov';
      if (!{'mp4', 'mov', 'm4v'}.contains(ext)) {
        errorToast('Unsupported format. Supported: MP4, MOV');
        return;
      }
      Get.toNamed(
        '/compress/video',
        arguments: {'path': path},
      );
    } catch (e) {
      errorToast('Failed to pick video');
    }
  }
}
