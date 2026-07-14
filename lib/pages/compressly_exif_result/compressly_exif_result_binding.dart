import 'package:get/get.dart';
import 'compressly_exif_result_logic.dart';
class CompresslyExifResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyExifResultLogic());
  }
}
