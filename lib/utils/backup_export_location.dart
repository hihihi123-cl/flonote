import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:open_file_manager/open_file_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PickedBackupFile {
  const PickedBackupFile({required this.path, required this.isZip});

  final String path;
  final bool isZip;
}

class BackupExportLocation {
  static const subDirName = 'FloNote';

  static bool isBackupFile(String path) {
    return path.endsWith('.zip') || path.endsWith('.json');
  }

  static bool isPersistentPublicPath(String path) {
    final normalized = path.replaceAll('\\', '/');
    return normalized.contains('/Download/$subDirName') &&
        !normalized.contains('/Android/data/') &&
        !normalized.contains('/Android/media/');
  }

  static Directory? get publicDownloadsDir {
    if (!Platform.isAndroid) return null;
    return Directory('/storage/emulated/0/Download/$subDirName');
  }

  static Future<Directory?> _tryPublicDownloadsDir() async {
    final dir = publicDownloadsDir;
    if (dir == null) return null;
    try {
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final probe = File('${dir.path}/.flonote_probe');
      await probe.writeAsString('ok', flush: true);
      await probe.delete();
      return dir;
    } catch (e) {
      debugPrint('public Downloads unavailable: $e');
      return null;
    }
  }

  static Future<Directory> resolveDirectory() async {
    final publicDir = await _tryPublicDownloadsDir();
    if (publicDir != null) return publicDir;

    final downloads = await getDownloadsDirectory();
    final base = downloads ?? await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$subDirName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<File> persistExport(Uint8List bytes, String fileName) async {
    final publicDir = await _tryPublicDownloadsDir();
    if (publicDir != null) {
      final file = File('${publicDir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      return file;
    }

    final dir = await resolveDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<String?> saveBackupAs(Uint8List bytes, String fileName) async {
    return FilePicker.platform.saveFile(
      fileName: fileName,
      bytes: bytes,
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
  }

  static Future<PickedBackupFile?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip', 'json'],
      allowMultiple: false,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final picked = result.files.single;
    final lowerName = (picked.name).toLowerCase();
    if (!lowerName.endsWith('.zip') && !lowerName.endsWith('.json')) {
      return null;
    }

    String? path = picked.path;
    if (path == null && picked.bytes != null) {
      final tempDir = await getTemporaryDirectory();
      path = '${tempDir.path}/${picked.name}';
      await File(path).writeAsBytes(picked.bytes!, flush: true);
    }
    if (path == null) return null;

    return PickedBackupFile(path: path, isZip: lowerName.endsWith('.zip'));
  }

  static Future<List<File>> listBackupFiles() async {
    final files = <File>[];
    final seen = <String>{};

    Future<void> collectFrom(Directory? directory) async {
      if (directory == null || !await directory.exists()) return;
      await for (final entity in directory.list()) {
        if (entity is! File || !isBackupFile(entity.path)) continue;
        if (seen.add(entity.path)) {
          files.add(entity);
        }
      }
    }

    await collectFrom(await _tryPublicDownloadsDir());
    await collectFrom(await resolveDirectory());

    final appDir = await getApplicationDocumentsDirectory();
    await collectFrom(appDir);

    files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    return files;
  }

  static Future<int> deleteBackupFiles(Iterable<String> paths) async {
    var count = 0;
    for (final path in paths) {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        count++;
      }
    }
    return count;
  }

  static Future<bool> openDirectory(String dirPath) async {
    try {
      if (Platform.isAndroid) {
        final folderPath = _androidFolderPath(dirPath);
        await openFileManager(
          androidConfig: AndroidConfig(
            folderType: AndroidFolderType.other,
            folderPath: folderPath,
          ),
        );
        return true;
      }

      if (Platform.isIOS) {
        final folderPath = dirPath.split('/').last;
        await openFileManager(
          iosConfig: IosConfig(folderPath: folderPath),
        );
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('openDirectory failed: $e');
      return false;
    }
  }

  static String _androidFolderPath(String dirPath) {
    const downloadMarker = '/Download/';
    final downloadIndex = dirPath.indexOf(downloadMarker);
    if (downloadIndex != -1) {
      return 'Download/${dirPath.substring(downloadIndex + downloadMarker.length)}';
    }

    if (dirPath.endsWith('/Download') || dirPath.endsWith('\\Download')) {
      return 'Download';
    }

    const androidStoragePrefix = '/storage/emulated/0/';
    if (dirPath.startsWith(androidStoragePrefix)) {
      return dirPath.substring(androidStoragePrefix.length);
    }

    return dirPath;
  }

  static Future<void> shareFile(String filePath, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        subject: subject,
      ),
    );
  }
}
