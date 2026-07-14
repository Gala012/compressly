import 'package:get/get.dart';
import 'compressly_video_compress_logic.dart';
class CompresslyVideoCompressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyVideoCompressLogic());
  }
}
