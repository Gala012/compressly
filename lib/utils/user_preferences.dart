import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
class UserPreferences {
  UserPreferences._();
  static final UserPreferences instance = UserPreferences._();
  static const _recentTargetKey = 'recent_target_sizes';
  static const _lastExifModeKey = 'last_exif_mode';
  static const _gridCropDirectionKey = 'grid_crop_direction';
  static const _gridCropGridKey = 'grid_crop_grid';
  static const _gridCropPresetKey = 'grid_crop_preset_id';
  static const validExifModes = {'gps', 'device', 'keep_time', 'all'};
  Future<String?> getLastExifMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mode = prefs.getString(_lastExifModeKey);
      if (mode != null && validExifModes.contains(mode)) return mode;
      return null;
    } catch (_) {
      return null;
    }
  }
  Future<void> setLastExifMode(String mode) async {
    if (!validExifModes.contains(mode)) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastExifModeKey, mode);
    } catch (_) {}
  }
  Future<List<int>> getRecentTargets(
    String mediaType, {
    int limit = 3,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_recentTargetKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      final filtered = list
          .map((e) => e as Map<String, dynamic>)
          .where((e) => e['mediaType'] == mediaType)
          .toList()
        ..sort((a, b) => (b['ts'] as int).compareTo(a['ts'] as int));
      final result = <int>[];
      for (final item in filtered) {
        final kb = item['targetKb'] as int;
        if (!result.contains(kb)) result.add(kb);
        if (result.length >= limit) break;
      }
      return result;
    } catch (_) {
      return [];
    }
  }
  Future<void> addRecentTarget(String mediaType, int targetKb) async {
    if (targetKb <= 0) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_recentTargetKey);
      final list = raw == null || raw.isEmpty
          ? <Map<String, dynamic>>[]
          : (jsonDecode(raw) as List<dynamic>)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
      list.removeWhere(
        (e) => e['mediaType'] == mediaType && e['targetKb'] == targetKb,
      );
      list.insert(0, {
        'mediaType': mediaType,
        'targetKb': targetKb,
        'ts': DateTime.now().millisecondsSinceEpoch,
      });
      final byMedia = <String, List<Map<String, dynamic>>>{};
      for (final item in list) {
        final type = item['mediaType'] as String;
        byMedia.putIfAbsent(type, () => []).add(item);
      }
      final trimmed = <Map<String, dynamic>>[];
      for (final entries in byMedia.values) {
        entries.sort((a, b) => (b['ts'] as int).compareTo(a['ts'] as int));
        final seen = <int>{};
        for (final entry in entries) {
          final kb = entry['targetKb'] as int;
          if (seen.contains(kb)) continue;
          seen.add(kb);
          trimmed.add(entry);
          if (seen.length >= 3) break;
        }
      }
      await prefs.setString(_recentTargetKey, jsonEncode(trimmed));
    } catch (_) {}
  }
  Future<({int direction, int grid, String? presetId})?> getGridCropSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey(_gridCropDirectionKey) ||
          !prefs.containsKey(_gridCropGridKey)) {
        return null;
      }
      final direction = prefs.getInt(_gridCropDirectionKey) ?? 0;
      final grid = prefs.getInt(_gridCropGridKey) ?? 0;
      final presetId = prefs.getString(_gridCropPresetKey);
      return (
        direction: direction.clamp(0, 1),
        grid: grid.clamp(0, 3),
        presetId: presetId,
      );
    } catch (_) {
      return null;
    }
  }
  Future<void> saveGridCropSettings({
    required int direction,
    required int grid,
    String? presetId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_gridCropDirectionKey, direction.clamp(0, 1));
      await prefs.setInt(_gridCropGridKey, grid.clamp(0, 3));
      if (presetId == null || presetId.isEmpty) {
        await prefs.remove(_gridCropPresetKey);
      } else {
        await prefs.setString(_gridCropPresetKey, presetId);
      }
    } catch (_) {}
  }
}
