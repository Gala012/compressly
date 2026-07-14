import 'package:get/get.dart';
import 'compressly_result_logic.dart';
class CompresslyResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyResultLogic());
  }
}
