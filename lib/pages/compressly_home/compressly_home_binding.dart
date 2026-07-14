import 'package:get/get.dart';
import 'compressly_home_logic.dart';
class CompresslyHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyHomeLogic());
  }
}
