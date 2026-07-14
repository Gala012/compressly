import 'package:get/get.dart';
import 'compressly_image_compress_logic.dart';
class CompresslyImageCompressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyImageCompressLogic());
  }
}
