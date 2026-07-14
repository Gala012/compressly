import 'package:get/get.dart';
import 'compressly_settings_logic.dart';
class CompresslySettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslySettingsLogic());
  }
}
