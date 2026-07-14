enum FeasibilityStatus { none, alreadyMet, reachable, tight, unlikely }
class TargetScenario {
  final String id;
  final String label;
  final String subtitle;
  final int targetKb;
  final List<String> mediaTypes;
  const TargetScenario({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.targetKb,
    required this.mediaTypes,
  });
}
class FeasibilityResult {
  final FeasibilityStatus status;
  final double progress;
  final String hint;
  const FeasibilityResult({
    required this.status,
    required this.progress,
    required this.hint,
  });
}
class CompresslyTargetSizeHelper {
  static const _allScenarios = [
    TargetScenario(
      id: 'img_messaging',
      label: 'Messaging',
      subtitle: 'Chat apps, ≤2 MB',
      targetKb: 2048,
      mediaTypes: ['image'],
    ),
    TargetScenario(
      id: 'img_email',
      label: 'Email Attach',
      subtitle: 'Email-friendly size',
      targetKb: 500,
      mediaTypes: ['image'],
    ),
    TargetScenario(
      id: 'img_id',
      label: 'ID Photo',
      subtitle: 'Forms & uploads',
      targetKb: 200,
      mediaTypes: ['image'],
    ),
    TargetScenario(
      id: 'img_ecommerce',
      label: 'E-commerce',
      subtitle: 'Product listing',
      targetKb: 500,
      mediaTypes: ['image'],
    ),
    TargetScenario(
      id: 'vid_social',
      label: 'Social Share',
      subtitle: 'Messaging apps',
      targetKb: 25600,
      mediaTypes: ['video'],
    ),
    TargetScenario(
      id: 'vid_quick',
      label: 'Quick Send',
      subtitle: 'Fast upload',
      targetKb: 10240,
      mediaTypes: ['video'],
    ),
    TargetScenario(
      id: 'aud_podcast',
      label: 'Podcast Clip',
      subtitle: 'Long-form audio',
      targetKb: 20480,
      mediaTypes: ['audio'],
    ),
    TargetScenario(
      id: 'aud_share',
      label: 'Share',
      subtitle: 'Short audio clip',
      targetKb: 5120,
      mediaTypes: ['audio'],
    ),
  ];
  static List<TargetScenario> scenariosFor(String mediaType) {
    return _allScenarios
        .where((s) => s.mediaTypes.contains(mediaType))
        .toList();
  }
  static int suggestTargetKb({
    required int fileBytes,
    required String mediaType,
    required List<int> presets,
  }) {
    if (fileBytes <= 0) return 0;
    int suggested;
    switch (mediaType) {
      case 'video':
        if (fileBytes > 50 * 1024 * 1024) {
          suggested = 51200;
        } else if (fileBytes > 25 * 1024 * 1024) {
          suggested = 25600;
        } else {
          suggested = 10240;
        }
        break;
      case 'audio':
        suggested = fileBytes > 20 * 1024 * 1024 ? 20480 : 5120;
        break;
      default:
        if (fileBytes > 5 * 1024 * 1024) {
          suggested = 2048;
        } else if (fileBytes > 2 * 1024 * 1024) {
          suggested = 2048;
        } else if (fileBytes > 500 * 1024) {
          suggested = 500;
        } else {
          suggested = 200;
        }
    }
    if (presets.isEmpty) return suggested;
    if (presets.contains(suggested)) return suggested;
    var closest = presets.first;
    var minDiff = (suggested - closest).abs();
    for (final p in presets) {
      final diff = (suggested - p).abs();
      if (diff < minDiff) {
        minDiff = diff;
        closest = p;
      }
    }
    return closest;
  }
  static int estimateMinAchievableKb({
    required int fileBytes,
    required String mediaType,
    int imageWidth = 0,
    int imageHeight = 0,
    bool hasAlpha = false,
  }) {
    if (fileBytes <= 0) return 0;
    if (mediaType == 'image') {
      final ratioFloor = (fileBytes * 0.12 / 1024).ceil();
      final pixelFloor = imageWidth > 0 && imageHeight > 0
          ? (imageWidth * imageHeight / 800).ceil()
          : 0;
      var minKb = ratioFloor > pixelFloor ? ratioFloor : pixelFloor;
      if (hasAlpha) minKb = (minKb * 1.3).ceil();
      return minKb.clamp(1, (fileBytes / 1024).ceil());
    }
    return (fileBytes * 0.3 / 1024).ceil().clamp(1, (fileBytes / 1024).ceil());
  }
  static FeasibilityResult computeFeasibility({
    required int fileBytes,
    required int targetKb,
    required int minAchievableKb,
  }) {
    if (fileBytes <= 0 || targetKb <= 0) {
      return const FeasibilityResult(
        status: FeasibilityStatus.none,
        progress: 0,
        hint: '',
      );
    }
    final fileKb = fileBytes / 1024;
    final ratio = targetKb / fileKb;
    final progress = ratio.clamp(0.0, 1.0);
    if (fileBytes <= targetKb * 1024) {
      return FeasibilityResult(
        status: FeasibilityStatus.alreadyMet,
        progress: 1,
        hint: 'File already meets the target size',
      );
    }
    if (targetKb < minAchievableKb) {
      return FeasibilityResult(
        status: FeasibilityStatus.unlikely,
        progress: progress,
        hint: 'Target may be too small, min ~$minAchievableKb KB',
      );
    }
    if (ratio >= 0.5) {
      return FeasibilityResult(
        status: FeasibilityStatus.reachable,
        progress: progress,
        hint: 'Likely reachable with moderate compression',
      );
    }
    if (ratio >= 0.25) {
      return FeasibilityResult(
        status: FeasibilityStatus.tight,
        progress: progress,
        hint: 'Tight target — quality may drop noticeably',
      );
    }
    return FeasibilityResult(
      status: FeasibilityStatus.unlikely,
      progress: progress,
      hint: 'Target may be too small, min ~$minAchievableKb KB',
    );
  }
  static String formatKbLabel(int kb) {
    if (kb < 1024) return '≤$kb KB';
    final mb = kb / 1024;
    return mb == mb.roundToDouble()
        ? '≤${mb.toInt()} MB'
        : '≤${mb.toStringAsFixed(1)} MB';
  }
}
