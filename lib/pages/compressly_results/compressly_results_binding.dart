import 'package:get/get.dart';
import 'compressly_results_logic.dart';
class CompresslyResultsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyResultsLogic());
  }
}
