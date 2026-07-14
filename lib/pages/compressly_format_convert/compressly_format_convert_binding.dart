import 'package:get/get.dart';
import 'compressly_format_convert_logic.dart';
class CompresslyFormatConvertBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompresslyFormatConvertLogic());
  }
}
