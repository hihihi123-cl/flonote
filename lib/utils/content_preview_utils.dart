import 'package:flutter/material.dart';

import '../models/journal_entry.dart';
import 'theme.dart';
import 'app_fonts.dart';
import 'color_utils.dart';
import 'inline_style_codec.dart';
import 'paragraph_content_renderer.dart';
import 'paragraph_style_codec.dart';

class ContentPreviewUtils {
  static final _mediaMarkers = RegExp(r'\[(image|audio|img|aud)(:[^\]]*)?\]');
  static final _todoMarkers = RegExp(r'\[todo:[^\]]*\]');
  static final _residualMarkers = RegExp(r'\[[^\]]*\]');

  static String stripAllMarkers(String text) {
    if (text.isEmpty) return '';

    final para = ParagraphStyleCodec.decodeLines(text);
    final inline = InlineStyleCodec.decode(para.plain);
    var plain = inline.plain
        .replaceAll(_mediaMarkers, '')
        .replaceAll(_todoMarkers, '')
        .replaceAll(_residualMarkers, '');

    return plain
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  static TextStyle previewBaseStyle(JournalEntry entry, Color fallbackColor) {
    final size = entry.fontSize > 0 ? entry.fontSize.clamp(12.0, 32.0) : 14.0;
    var style = TextStyle(
      fontSize: size,
      height: 1.5,
      color: parseHexColor(entry.textColor) ?? fallbackColor,
    );
    return AppFonts.applyToStyle(entry.fontFamily, style);
  }

  static TextSpan previewSpan(JournalEntry entry, Color fallbackColor) {
    return ParagraphContentRenderer.buildPreviewSpan(
      entry.content,
      previewBaseStyle(entry, fallbackColor),
    );
  }

  static TextSpan previewSpanWithHighlight(
    JournalEntry entry,
    Color fallbackColor,
    String query,
  ) {
    final span = previewSpan(entry, fallbackColor);
    if (query.trim().isEmpty) return span;
    return _highlightSpan(span, query.trim());
  }

  static bool entryMatchesQuery(JournalEntry entry, String query) {
    final lowerQuery = query.toLowerCase();
    if (entry.title.toLowerCase().contains(lowerQuery)) return true;
    if (entry.tags.any((tag) => tag.toLowerCase().contains(lowerQuery))) return true;
    final plain = stripAllMarkers(entry.content);
    return plain.toLowerCase().contains(lowerQuery);
  }

  static TextSpan _highlightSpan(TextSpan span, String query) {
    final lowerQuery = query.toLowerCase();
    final children = span.children;
    if (children != null && children.isNotEmpty) {
      return TextSpan(
        style: span.style,
        children: children
            .map((child) => child is TextSpan ? _highlightSpan(child, query) : child)
            .toList(),
      );
    }

    final text = span.text ?? '';
    if (text.isEmpty) return span;

    final lowerText = text.toLowerCase();
    final parts = <InlineSpan>[];
    var start = 0;
    var index = lowerText.indexOf(lowerQuery, start);

    while (index != -1) {
      if (index > start) {
        parts.add(TextSpan(text: text.substring(start, index), style: span.style));
      }
      parts.add(TextSpan(
        text: text.substring(index, index + query.length),
        style: (span.style ?? const TextStyle()).copyWith(
          backgroundColor: AppTheme.accentColor.withValues(alpha: 0.15),
          color: AppTheme.accentColor,
          fontWeight: FontWeight.w700,
        ),
      ));
      start = index + query.length;
      index = lowerText.indexOf(lowerQuery, start);
    }

    if (start < text.length) {
      parts.add(TextSpan(text: text.substring(start), style: span.style));
    }

    return parts.isEmpty ? span : TextSpan(children: parts, style: span.style);
  }
}
