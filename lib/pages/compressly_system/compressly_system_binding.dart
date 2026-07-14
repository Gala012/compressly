import 'package:get/get.dart';

import 'compressly_system_logic.dart';

class CompresslySystemBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      CompresslySystemLogic(),
      permanent: true,
    );
  }
}
