import 'package:get/get.dart';
import 'compressly_resize_logic.dart';
class CompresslyResizeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyResizeLogic());
  }
}
