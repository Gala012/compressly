import 'package:get/get.dart';
import 'compressly_audio_compress_logic.dart';
class CompresslyAudioCompressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyAudioCompressLogic());
  }
}
