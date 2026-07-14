import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../utils/index.dart';
class CompresslyAudioPickSheet {
  static const supportedExts = {'mp3', 'aac', 'm4a', 'wav', 'flac', 'ogg'};
  static Future<String?> pick() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: Platform.isIOS ? FileType.any : FileType.custom,
        allowedExtensions: Platform.isIOS ? null : supportedExts.toList(),
        withData: Platform.isIOS,
        allowCompression: false,
        onFileLoading: (status) {
        },
      );
      if (result == null || result.files.isEmpty) return null;
      final path = await _resolvePlatformFilePath(result.files.single);
      if (path == null) {
        errorToast('Failed to read selected file');
      }
      return path;
    } catch (_) {
      errorToast('Failed to pick file');
      return null;
    }
  }
  static Future<String?> _resolvePlatformFilePath(PlatformFile file) async {
    if (file.path != null && file.path!.isNotEmpty) {
      final local = File(file.path!);
      if (local.existsSync()) {
        var length = await local.length();
        if (length > 0) return file.path;
        for (var i = 0; i < 15; i++) {
          await Future.delayed(const Duration(milliseconds: 400));
          if (!local.existsSync()) continue;
          length = await local.length();
          if (length > 0) return file.path;
        }
      }
    }
    if (file.bytes != null && file.bytes!.isNotEmpty) {
      final dir = await getTemporaryDirectory();
      final rawName = _safeFileName(file.name);
      final cached = File(p.join(dir.path, rawName));
      await cached.writeAsBytes(file.bytes!, flush: true);
      return cached.path;
    }
    return null;
  }
  static String _safeFileName(String name) {
    var base = name.trim();
    if (base.isEmpty) {
      base = 'audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
    }
    base = p.basename(base);
    if (p.extension(base).isEmpty) {
      base = '$base.m4a';
    }
    return base;
  }
  static String extensionFrom(String path, String name) {
    var ext = p.extension(path).replaceFirst('.', '').toLowerCase();
    if (ext.isNotEmpty) return ext;
    ext = p.extension(name).replaceFirst('.', '').toLowerCase();
    if (ext.isNotEmpty) return ext;
    return 'm4a';
  }
  static bool isSupportedExtension(String ext) =>
      ext.isEmpty || supportedExts.contains(ext);
}
