import 'package:get/get.dart';
import 'compressly_compress_to_size_logic.dart';
class CompresslyCompressToSizeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyCompressToSizeLogic(), fenix: true);
  }
}
