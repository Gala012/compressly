import 'package:get/get.dart';
import '../compressly_results/compressly_results_logic.dart';
class CompresslyTabLogic extends GetxController {
  static const resultsTabIndex = 1;
  final currentIndex = 0.obs;
  void onTabTap(int index) {
    currentIndex.value = index;
    if (index == resultsTabIndex && Get.isRegistered<CompresslyResultsLogic>()) {
      Get.find<CompresslyResultsLogic>().loadHistory();
    }
  }
  void openResultsTab() {
    onTabTap(resultsTabIndex);
  }
}
