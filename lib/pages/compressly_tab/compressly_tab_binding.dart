import 'package:get/get.dart';
import '../compressly_home/compressly_home_logic.dart';
import '../compressly_settings/compressly_settings_logic.dart';
import '../compressly_results/compressly_results_logic.dart';
import 'compressly_tab_logic.dart';
class CompresslyTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyTabLogic());
    Get.lazyPut(() => CompresslyHomeLogic());
    Get.lazyPut(() => CompresslyResultsLogic());
    Get.lazyPut(() => CompresslySettingsLogic());
  }
}
