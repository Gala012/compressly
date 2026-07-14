import 'dart:io';
import 'package:get/get.dart';
import '../db_compressly/data.dart';
import '../db_compressly/db_compressly_entity.dart';
import '../pages/compressly_results/compressly_results_logic.dart';
class CompresslyHistoryHelper {
  CompresslyHistoryHelper._();
  static Future<void> save({
    required String feature,
    required String inputPath,
    required String outputPath,
    String? thumbnailPath,
  }) async {
    if (outputPath.isEmpty || !File(outputPath).existsSync()) return;
    await DbCompressly.instance.insertHistory(HistoryEntity(
      feature: feature,
      inputPath: inputPath,
      outputPath: outputPath,
      thumbnailPath: thumbnailPath,
      createdAt: DateTime.now().toIso8601String(),
    ));
    _refreshResultsIfNeeded();
  }
  static Future<void> saveBatch({
    required String feature,
    required List<({String inputPath, String outputPath})> items,
  }) async {
    final createdAt = DateTime.now().toIso8601String();
    for (final item in items) {
      if (item.outputPath.isEmpty || !File(item.outputPath).existsSync()) {
        continue;
      }
      await DbCompressly.instance.insertHistory(HistoryEntity(
        feature: feature,
        inputPath: item.inputPath,
        outputPath: item.outputPath,
        createdAt: createdAt,
      ));
    }
    _refreshResultsIfNeeded();
  }
  static void _refreshResultsIfNeeded() {
    if (Get.isRegistered<CompresslyResultsLogic>()) {
      Get.find<CompresslyResultsLogic>().loadHistory();
    }
  }
}
