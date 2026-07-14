import 'dart:io';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
class MediaSaveResult {
  final bool success;
  final String? savedPath;
  final bool isAudio;
  const MediaSaveResult({
    required this.success,
    this.savedPath,
    this.isAudio = false,
  });
}
class CompresslyMediaSaver {
  CompresslyMediaSaver._();
  static const _videoExts = {'mp4', 'mov', 'm4v', 'mkv'};
  static const _audioExts = {'mp3', 'aac', 'm4a', 'wav', 'flac', 'ogg'};
  static const _audioFolder = 'Compressly';
  static bool isVideoPath(String path) {
    if (path.isEmpty) return false;
    final ext = p.extension(path).replaceFirst('.', '').toLowerCase();
    return _videoExts.contains(ext);
  }
  static bool isAudioPath(String path) {
    if (path.isEmpty) return false;
    final ext = p.extension(path).replaceFirst('.', '').toLowerCase();
    return _audioExts.contains(ext);
  }
  static Future<MediaSaveResult> saveToAlbum(
    String path, {
    int? nameSuffix,
  }) async {
    final file = File(path);
    if (!file.existsSync()) {
      return const MediaSaveResult(success: false);
    }
    if (isAudioPath(path)) {
      final savedPath = await saveAudio(path, nameSuffix: nameSuffix);
      return MediaSaveResult(
        success: savedPath != null,
        savedPath: savedPath,
        isAudio: true,
      );
    }
    final suffix = nameSuffix ?? DateTime.now().millisecondsSinceEpoch;
    if (isVideoPath(path)) {
      final result = await ImageGallerySaverPlus.saveFile(path);
      return MediaSaveResult(success: result['isSuccess'] == true);
    }
    final bytes = await file.readAsBytes();
    final ext = p.extension(path).replaceFirst('.', '');
    final name = 'compressly_$suffix${ext.isNotEmpty ? '.$ext' : ''}';
    final result = await ImageGallerySaverPlus.saveImage(bytes, name: name);
    return MediaSaveResult(success: result['isSuccess'] == true);
  }
  static Future<String?> saveAudio(String path, {int? nameSuffix}) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    try {
      final destDir = await _audioSaveDirectory();
      if (!await destDir.exists()) {
        await destDir.create(recursive: true);
      }
      final fileName = _uniqueFileName(path, nameSuffix);
      final destPath = p.join(destDir.path, fileName);
      await file.copy(destPath);
      return File(destPath).existsSync() ? destPath : null;
    } catch (_) {
      return null;
    }
  }
  static String saveAudioSuccessMessage([String? savedPath]) {
    final fileName =
        savedPath != null ? p.basename(savedPath) : 'audio file';
    if (Platform.isIOS) {
      return '$fileName saved. Open Files > On My iPhone > Compressly';
    }
    if (_isPublicAndroidPath(savedPath)) {
      return '$fileName saved to Downloads/$_audioFolder';
    }
    return '$fileName saved. Tap Share to export to other apps';
  }
  static String saveAudioLocationHint([String? savedPath]) {
    if (Platform.isIOS) {
      return 'Open the Files app, then browse:\n'
          'On My iPhone > Compressly > $_audioFolder';
    }
    if (_isPublicAndroidPath(savedPath)) {
      return 'Open your file manager, then browse:\n'
          'Downloads > $_audioFolder';
    }
    return 'The file is stored inside the app folder.\n'
        'Tap Share below to save it to Downloads, Drive, or other apps.';
  }
  static bool _isPublicAndroidPath(String? savedPath) {
    if (!Platform.isAndroid || savedPath == null) return false;
    final normalized = savedPath.toLowerCase();
    return normalized.contains('/download/') ||
        normalized.contains('/downloads/');
  }
  static Future<Directory> _audioSaveDirectory() async {
    if (Platform.isAndroid) {
      final publicDir = await _tryPublicAndroidDownloadDir();
      if (publicDir != null) return publicDir;
      final downloads = await getDownloadsDirectory();
      if (downloads != null) {
        return Directory(p.join(downloads.path, _audioFolder));
      }
      final external = await getExternalStorageDirectory();
      if (external != null) {
        return Directory(p.join(external.path, _audioFolder));
      }
    }
    final documents = await getApplicationDocumentsDirectory();
    return Directory(p.join(documents.path, _audioFolder));
  }
  static Future<Directory?> _tryPublicAndroidDownloadDir() async {
    const candidates = [
      '/storage/emulated/0/Download',
      '/sdcard/Download',
    ];
    for (final base in candidates) {
      try {
        final dir = Directory(p.join(base, _audioFolder));
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
        final test = File(p.join(dir.path, '.compressly_write_test'));
        await test.writeAsString('ok', flush: true);
        await test.delete();
        return dir;
      } catch (_) {}
    }
    return null;
  }
  static String _uniqueFileName(String path, int? nameSuffix) {
    final base = p.basename(path);
    if (nameSuffix == null) return base;
    final ext = p.extension(base);
    final stem = p.basenameWithoutExtension(base);
    return ext.isEmpty ? '${stem}_$nameSuffix' : '${stem}_$nameSuffix$ext';
  }
}
