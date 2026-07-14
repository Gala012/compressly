import 'package:native_exif/native_exif.dart';
enum ExifFieldCategory { gps, device, time, other }
class ExifScanReport {
  final int imageCount;
  final int scannedCount;
  final int totalFields;
  final int riskScore;
  final Set<String> gpsFields;
  final Set<String> deviceFields;
  final Set<String> timeFields;
  final Set<String> otherFields;
  final int imagesWithGps;
  final int imagesWithDevice;
  final int imagesWithTime;
  final String recommendedMode;
  const ExifScanReport({
    required this.imageCount,
    required this.scannedCount,
    required this.totalFields,
    required this.riskScore,
    required this.gpsFields,
    required this.deviceFields,
    required this.timeFields,
    required this.otherFields,
    required this.imagesWithGps,
    required this.imagesWithDevice,
    required this.imagesWithTime,
    required this.recommendedMode,
  });
  static const empty = ExifScanReport(
    imageCount: 0,
    scannedCount: 0,
    totalFields: 0,
    riskScore: 0,
    gpsFields: {},
    deviceFields: {},
    timeFields: {},
    otherFields: {},
    imagesWithGps: 0,
    imagesWithDevice: 0,
    imagesWithTime: 0,
    recommendedMode: 'all',
  );
  bool get hasMetadata => totalFields > 0;
  String get riskLevelLabel {
    if (riskScore >= 70) return 'High';
    if (riskScore >= 35) return 'Medium';
    if (riskScore > 0) return 'Low';
    return 'None';
  }
  int riskScoreAfterMode(String mode) {
    switch (mode) {
      case 'all':
        return 0;
      case 'gps':
        return _scoreFrom(
          gps: const {},
          device: deviceFields,
          time: timeFields,
          other: otherFields,
        );
      case 'device':
        return _scoreFrom(
          gps: gpsFields,
          device: const {},
          time: timeFields,
          other: otherFields,
        );
      case 'keep_time':
        return _scoreFrom(
          gps: gpsFields,
          device: deviceFields,
          time: const {},
          other: const {},
        );
      default:
        return riskScore;
    }
  }
  static int _scoreFrom({
    required Set<String> gps,
    required Set<String> device,
    required Set<String> time,
    required Set<String> other,
  }) {
    final gpsScore = (gps.length * 15).clamp(0, 30);
    final deviceScore = (device.length * 10).clamp(0, 30);
    final timeScore = (time.length * 5).clamp(0, 20);
    final otherScore = (other.length * 2).clamp(0, 20);
    return (gpsScore + deviceScore + timeScore + otherScore).clamp(0, 100);
  }
}
class ExifProcessResult {
  final int bytes;
  final List<String> removedFields;
  const ExifProcessResult({
    required this.bytes,
    required this.removedFields,
  });
}
class CompresslyExifScanner {
  CompresslyExifScanner._();
  static const deviceKeywords = [
    'make',
    'model',
    'software',
    'serial',
    'lens',
    'camera',
    'uniquecameramodel',
  ];
  static const timeKeywords = ['datetime', 'date', 'time'];
  static ExifFieldCategory categorize(String key) {
    final kl = key.toLowerCase();
    if (kl.contains('gps')) return ExifFieldCategory.gps;
    if (deviceKeywords.any((kw) => kl.contains(kw))) {
      return ExifFieldCategory.device;
    }
    if (timeKeywords.any((kw) => kl.contains(kw))) {
      return ExifFieldCategory.time;
    }
    return ExifFieldCategory.other;
  }
  static Future<Map<String, Object>?> readAttributes(String path) async {
    try {
      final exif = await Exif.fromPath(path);
      final attrs = await exif.getAttributes();
      await exif.close();
      return attrs;
    } catch (_) {
      return null;
    }
  }
  static Future<ExifScanReport> scanPaths(List<String> paths) async {
    if (paths.isEmpty) return ExifScanReport.empty;
    final gpsFields = <String>{};
    final deviceFields = <String>{};
    final timeFields = <String>{};
    final otherFields = <String>{};
    var imagesWithGps = 0;
    var imagesWithDevice = 0;
    var imagesWithTime = 0;
    var scannedCount = 0;
    for (final path in paths) {
      final attrs = await readAttributes(path);
      if (attrs == null || attrs.isEmpty) continue;
      scannedCount++;
      var fileHasGps = false;
      var fileHasDevice = false;
      var fileHasTime = false;
      for (final key in attrs.keys) {
        switch (categorize(key)) {
          case ExifFieldCategory.gps:
            gpsFields.add(key);
            fileHasGps = true;
          case ExifFieldCategory.device:
            deviceFields.add(key);
            fileHasDevice = true;
          case ExifFieldCategory.time:
            timeFields.add(key);
            fileHasTime = true;
          case ExifFieldCategory.other:
            otherFields.add(key);
        }
      }
      if (fileHasGps) imagesWithGps++;
      if (fileHasDevice) imagesWithDevice++;
      if (fileHasTime) imagesWithTime++;
    }
    final totalFields =
        gpsFields.length + deviceFields.length + timeFields.length + otherFields.length;
    final riskScore = ExifScanReport._scoreFrom(
      gps: gpsFields,
      device: deviceFields,
      time: timeFields,
      other: otherFields,
    );
    return ExifScanReport(
      imageCount: paths.length,
      scannedCount: scannedCount,
      totalFields: totalFields,
      riskScore: riskScore,
      gpsFields: gpsFields,
      deviceFields: deviceFields,
      timeFields: timeFields,
      otherFields: otherFields,
      imagesWithGps: imagesWithGps,
      imagesWithDevice: imagesWithDevice,
      imagesWithTime: imagesWithTime,
      recommendedMode: _recommendMode(
        imagesWithGps: imagesWithGps,
        imagesWithDevice: imagesWithDevice,
        imagesWithTime: imagesWithTime,
        totalFields: totalFields,
      ),
    );
  }
  static String _recommendMode({
    required int imagesWithGps,
    required int imagesWithDevice,
    required int imagesWithTime,
    required int totalFields,
  }) {
    if (totalFields == 0) return 'all';
    if (imagesWithGps > 0 && imagesWithDevice == 0 && imagesWithTime == 0) {
      return 'gps';
    }
    if (imagesWithDevice > 0 && imagesWithGps == 0) return 'device';
    if (imagesWithTime > 0 && (imagesWithGps > 0 || imagesWithDevice > 0)) {
      return 'keep_time';
    }
    if (imagesWithGps > 0) return 'gps';
    if (imagesWithDevice > 0) return 'device';
    return 'all';
  }
  static List<String> computeRemovedFields(
    Map<String, Object> attrs,
    String mode,
  ) {
    if (attrs.isEmpty) return const ['No EXIF data found'];
    final removed = <String>[];
    switch (mode) {
      case 'all':
        removed.addAll(attrs.keys);
      case 'gps':
        for (final key in attrs.keys) {
          if (categorize(key) == ExifFieldCategory.gps) removed.add(key);
        }
      case 'device':
        for (final key in attrs.keys) {
          if (categorize(key) == ExifFieldCategory.device) removed.add(key);
        }
      case 'keep_time':
        for (final key in attrs.keys) {
          if (categorize(key) != ExifFieldCategory.time) removed.add(key);
        }
    }
    return removed;
  }
}
