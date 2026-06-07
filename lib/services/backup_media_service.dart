import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

class BackupMediaService {
  static const archivePrefix = 'media/';

  static Set<String> collectPaths(Map<String, dynamic> entry) {
    final paths = <String>{};
    final bg = entry['backgroundImage'] as String?;
    if (bg != null && bg.isNotEmpty && bg != 'transparent') paths.add(bg);

    for (final item in entry['images'] as List<dynamic>? ?? const []) {
      final path = item as String;
      if (path.isNotEmpty) paths.add(path);
    }
    for (final item in entry['recordings'] as List<dynamic>? ?? const []) {
      final path = item as String;
      if (path.isNotEmpty) paths.add(path);
    }
    for (final item in entry['media'] as List<dynamic>? ?? const []) {
      final map = Map<String, dynamic>.from(item as Map);
      final path = map['path'] as String?;
      if (path != null && path.isNotEmpty) paths.add(path);
    }
    return paths;
  }

  static String _archiveNameFor(String localPath) {
    final base = localPath.split(Platform.pathSeparator).last;
    final digest = sha256.convert(utf8.encode(localPath)).toString().substring(0, 12);
    return '$archivePrefix${digest}_$base';
  }

  static Map<String, String> rewriteEntriesForExport(
    List<Map<String, dynamic>> entries,
  ) {
    final localToArchive = <String, String>{};

    for (final entry in entries) {
      for (final path in collectPaths(entry)) {
        localToArchive.putIfAbsent(path, () => _archiveNameFor(path));
      }
    }

    for (final entry in entries) {
      _replacePaths(entry, localToArchive);
    }

    return localToArchive;
  }

  static void _replacePaths(Map<String, dynamic> entry, Map<String, String> localToArchive) {
    String? mapPath(String? path) {
      if (path == null || path.isEmpty || path == 'transparent') return path;
      return localToArchive[path] ?? path;
    }

    entry['backgroundImage'] = mapPath(entry['backgroundImage'] as String?);

    final images = entry['images'] as List<dynamic>?;
    if (images != null) {
      entry['images'] = images.map((p) => mapPath(p as String) ?? p).toList();
    }

    final recordings = entry['recordings'] as List<dynamic>?;
    if (recordings != null) {
      entry['recordings'] = recordings.map((p) => mapPath(p as String) ?? p).toList();
    }

    final media = entry['media'] as List<dynamic>?;
    if (media != null) {
      entry['media'] = media.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        map['path'] = mapPath(map['path'] as String?) ?? map['path'];
        return map;
      }).toList();
    }
  }

  static Future<void> addMediaFilesToArchive(
    Archive archive,
    Map<String, String> localToArchive,
  ) async {
    for (final entry in localToArchive.entries) {
      final file = File(entry.key);
      if (!await file.exists()) continue;
      final bytes = await file.readAsBytes();
      archive.addFile(ArchiveFile(entry.value, bytes.length, bytes));
    }
  }

  static Future<Map<String, String>> restoreMediaFromArchive(Archive archive) async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/flo_media');
    if (!await dir.exists()) await dir.create(recursive: true);

    final archiveToLocal = <String, String>{};
    for (final file in archive.files) {
      if (!file.isFile || !file.name.startsWith(archivePrefix)) continue;
      final base = file.name.split('/').last;
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final dest = File('${dir.path}/${stamp}_$base');
      await dest.writeAsBytes(file.content as List<int>);
      archiveToLocal[file.name] = dest.path;
    }
    return archiveToLocal;
  }

  static void remapEntriesForImport(
    List<Map<String, dynamic>> entries,
    Map<String, String> archiveToLocal,
  ) {
    String remap(String path) {
      if (path.startsWith(archivePrefix)) {
        return archiveToLocal[path] ?? path;
      }
      return path;
    }

    for (final entry in entries) {
      final bg = entry['backgroundImage'] as String?;
      if (bg != null && bg.isNotEmpty) {
        entry['backgroundImage'] = remap(bg);
      }

      final images = entry['images'] as List<dynamic>?;
      if (images != null) {
        entry['images'] = images.map((p) => remap(p as String)).toList();
      }

      final recordings = entry['recordings'] as List<dynamic>?;
      if (recordings != null) {
        entry['recordings'] = recordings.map((p) => remap(p as String)).toList();
      }

      final media = entry['media'] as List<dynamic>?;
      if (media != null) {
        entry['media'] = media.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          final path = map['path'] as String?;
          if (path != null) map['path'] = remap(path);
          return map;
        }).toList();
      }
    }
  }
}
