import 'package:get/get.dart';
import 'compressly_grid_crop_result_logic.dart';
class CompresslyGridCropResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyGridCropResultLogic());
  }
}
