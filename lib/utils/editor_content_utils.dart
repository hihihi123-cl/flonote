import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/editor_media_item.dart';
import '../models/inline_text_style.dart';
import '../models/journal_entry.dart';
import '../models/media_attachment.dart';
import '../models/paragraph_line_style.dart';
import 'inline_style_codec.dart';
import 'paragraph_style_codec.dart';

class EditorContentUtils {
  static final _todoMarkers = RegExp(r'\[todo:([^\]]+)\]');
  static final _imgMarker = RegExp(r'\[img\]');
  static final _audMarker = RegExp(r'\[aud\]');

  static List<String> _imagePaths(JournalEntry entry) {
    if (entry.media.isNotEmpty) {
      return entry.media.where((m) => m.type == 'image').map((m) => m.path).toList();
    }
    return List<String>.from(entry.images);
  }

  static List<String> _audioPaths(JournalEntry entry) {
    if (entry.media.isNotEmpty) {
      return entry.media.where((m) => m.type == 'audio').map((m) => m.path).toList();
    }
    return List<String>.from(entry.recordings);
  }

  static String contentPlainText(String stored) {
    if (stored.isEmpty) return '';
    final para = ParagraphStyleCodec.decodeLines(stored);
    return InlineStyleCodec.decode(para.plain).plain;
  }

  static Future<String> persistMediaFile(String sourcePath) async {
    if (sourcePath.isEmpty) return sourcePath;
    final source = File(sourcePath);
    if (!await source.exists()) return sourcePath;

    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/flo_media');
    if (!await dir.exists()) await dir.create(recursive: true);

    final name = sourcePath.split(Platform.pathSeparator).last;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final dest = File('${dir.path}/${stamp}_$name');
    await source.copy(dest.path);
    return dest.path;
  }

  static List<EditorMediaItem> inlineMediaFromEntry(JournalEntry entry) {
    final fromMedia = entry.media
        .where((m) => m.type == 'image' || m.type == 'audio')
        .map((m) => EditorMediaItem(
              type: m.type,
              displayName: m.displayName.isNotEmpty
                  ? m.displayName
                  : EditorMediaItem.fileNameFromPath(m.path),
              filePath: m.path,
            ))
        .toList();
    if (fromMedia.isNotEmpty) return fromMedia;

    return _inlineMediaFromLegacy(entry);
  }

  static List<EditorMediaItem> _inlineMediaFromLegacy(JournalEntry entry) {
    final items = <EditorMediaItem>[];
    final imgPaths = _imagePaths(entry);
    final audPaths = _audioPaths(entry);
    final plain = contentPlainText(entry.content);
    var imgIdx = 0;
    var audIdx = 0;

    final markerRe = RegExp(r'\[(img|aud)\]');
    for (final m in markerRe.allMatches(plain)) {
      final type = m.group(1)!;
      if (type == 'img' && imgIdx < imgPaths.length) {
        items.add(EditorMediaItem(
          type: 'image',
          displayName: EditorMediaItem.fileNameFromPath(imgPaths[imgIdx]),
          filePath: imgPaths[imgIdx],
        ));
        imgIdx++;
      } else if (type == 'aud' && audIdx < audPaths.length) {
        items.add(EditorMediaItem(
          type: 'audio',
          displayName: EditorMediaItem.fileNameFromPath(audPaths[audIdx]),
          filePath: audPaths[audIdx],
        ));
        audIdx++;
      }
    }

    if (items.isEmpty) {
      for (final path in imgPaths) {
        items.add(EditorMediaItem(
          type: 'image',
          displayName: EditorMediaItem.fileNameFromPath(path),
          filePath: path,
        ));
      }
      for (final path in audPaths) {
        items.add(EditorMediaItem(
          type: 'audio',
          displayName: EditorMediaItem.fileNameFromPath(path),
          filePath: path,
        ));
      }
    }
    return items;
  }

  static List<EditorMediaItem> mediaItemsFromEntry(JournalEntry entry) {
    final items = List<EditorMediaItem>.from(inlineMediaFromEntry(entry));

    final todoInMedia = items.where((m) => m.type == 'todo').length;
    if (todoInMedia == 0 && entry.todos.isNotEmpty) {
      for (final t in entry.todos) {
        items.add(EditorMediaItem(
          type: 'todo',
          displayName: t.isDone ? '✓${t.text}' : t.text,
        ));
      }
    } else if (todoInMedia == 0) {
      for (final m in _todoMarkers.allMatches(entry.content)) {
        items.add(EditorMediaItem(type: 'todo', displayName: m.group(1)!));
      }
    }

    return items;
  }

  static ({
    String plain,
    List<InlineStyleSpan> spans,
    Map<int, ParagraphLineStyle> lineStyles,
  }) parseForEdit(JournalEntry? entry) {
    if (entry == null) {
      return (plain: '', spans: <InlineStyleSpan>[], lineStyles: <int, ParagraphLineStyle>{});
    }
    final para = ParagraphStyleCodec.decodeLines(entry.content);
    final inline = InlineStyleCodec.decode(para.plain);
    return (plain: inline.plain, spans: inline.spans, lineStyles: para.lineStyles);
  }

  static int markerIndexBefore(String text, int offset) {
    final safe = offset.clamp(0, text.length);
    return _imgMarker.allMatches(text.substring(0, safe)).length +
        _audMarker.allMatches(text.substring(0, safe)).length;
  }

  static List<EditorMediaItem> syncInlineMedia(
    String oldText,
    String newText,
    List<EditorMediaItem> media,
  ) {
    final markerRe = RegExp(r'\[(img|aud)\]');
    final oldMarkers = markerRe.allMatches(oldText).map((m) => m.group(1)!).toList();
    final newMarkers = markerRe.allMatches(newText).map((m) => m.group(1)!).toList();
    if (oldMarkers.length == newMarkers.length) return media;
    if (newMarkers.length > oldMarkers.length) return media;

    for (var i = 0; i < oldMarkers.length; i++) {
      if (i >= newMarkers.length || oldMarkers[i] != newMarkers[i]) {
        if (i < media.length) {
          final next = List<EditorMediaItem>.from(media)..removeAt(i);
          return next;
        }
        break;
      }
    }
    return media.take(newMarkers.length).toList();
  }

  static int visibleLength(String text) => text.trim().length;

  static String syncMediaMarkers(String plain, List<EditorMediaItem> mediaItems) {
    var result = plain;
    final imgNeeded = mediaItems.where((m) => m.type == 'image').length;
    final audNeeded = mediaItems.where((m) => m.type == 'audio').length;
    final imgHave = _imgMarker.allMatches(result).length;
    final audHave = _audMarker.allMatches(result).length;
    for (var i = imgHave; i < imgNeeded; i++) {
      result += '\n[img]';
    }
    for (var i = audHave; i < audNeeded; i++) {
      result += '\n[aud]';
    }
    return result;
  }

  static String finalizeContent(
    String plainText,
    List<InlineStyleSpan> spans,
    Map<int, ParagraphLineStyle> lineStyles,
  ) {
    final inline = InlineStyleCodec.encode(plainText, spans);
    return ParagraphStyleCodec.encodeLines(inline, lineStyles);
  }

  static String paragraphFingerprint(Map<int, ParagraphLineStyle> lineStyles) {
    final keys = lineStyles.keys.toList()..sort();
    return keys.map((k) {
      final s = lineStyles[k]!;
      return '$k:${s.quote ? 1 : 0}:${s.align}';
    }).join(';');
  }

  static List<TodoItem> parseTodosFromContent(String content) {
    return _todoMarkers.allMatches(content).map((m) {
      final raw = m.group(1)!;
      final isDone = raw.startsWith('✓');
      return TodoItem(text: isDone ? raw.substring(1) : raw, isDone: isDone);
    }).toList();
  }

  static List<MediaAttachment> toAttachments(List<EditorMediaItem> items) {
    return items
        .map((m) => MediaAttachment(type: m.type, path: m.filePath, displayName: m.displayName))
        .toList();
  }

}
