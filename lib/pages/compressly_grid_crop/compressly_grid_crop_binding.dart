import 'package:get/get.dart';
import 'compressly_grid_crop_logic.dart';
class CompresslyGridCropBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyGridCropLogic());
  }
}
