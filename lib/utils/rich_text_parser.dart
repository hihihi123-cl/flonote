import 'package:flutter/material.dart';
import 'app_fonts.dart';
import 'color_utils.dart';

class RichTextParser {
  static final _markerRe = RegExp(
    r'\[(img|aud)\]'
    r'|\[todo:([^\]]*)\]'
    r'|\[(bg|c|s|f):([^\]]+)\]'
    r'|\[(b|i|u|d)\]'
    r'|\[/(bg|c|s|f|b|i|u|d)\]',
  );

  static List<InlineSpan> parse(
    String src,
    TextStyle base, {
    String imageLabel = 'Image',
    String audioLabel = 'Audio',
    String taskLabel = 'Task',
  }) {
    if (src.isEmpty) return [TextSpan(text: '', style: base)];

    final spans = <InlineSpan>[];
    final colors = <Color>[];
    final sizes = <double>[];
    final fonts = <String?>[];
    final highlights = <Color>[];
    var bold = false;
    var italic = false;
    var underline = false;
    var strikethrough = false;

    TextStyle active() {
      var style = base;
      if (colors.isNotEmpty) style = style.copyWith(color: colors.last);
      if (sizes.isNotEmpty) style = style.copyWith(fontSize: sizes.last.clamp(12.0, 32.0));
      if (fonts.isNotEmpty) {
        final f = fonts.last;
        if (f != null && f != 'System') {
          style = AppFonts.applyToStyle(f, style);
        }
      }
      if (highlights.isNotEmpty) style = style.copyWith(backgroundColor: highlights.last);
      if (bold) style = style.copyWith(fontWeight: FontWeight.w700);
      if (italic) style = style.copyWith(fontStyle: FontStyle.italic);
      final decorations = <TextDecoration>[];
      if (underline) decorations.add(TextDecoration.underline);
      if (strikethrough) decorations.add(TextDecoration.lineThrough);
      if (decorations.isNotEmpty) {
        style = style.copyWith(
          decoration: TextDecoration.combine(decorations),
          decorationColor: style.color,
        );
      }
      return style.copyWith(height: base.height ?? 1.7);
    }

    var last = 0;
    for (final m in _markerRe.allMatches(src)) {
      if (m.start > last) {
        spans.add(TextSpan(text: src.substring(last, m.start), style: active()));
      }

      final token = m.group(0)!;
      _applyMarker(
        token,
        imageLabel: imageLabel,
        audioLabel: audioLabel,
        taskLabel: taskLabel,
        colors: colors,
        sizes: sizes,
        fonts: fonts,
        highlights: highlights,
        bold: () => bold,
        setBold: (v) => bold = v,
        italic: () => italic,
        setItalic: (v) => italic = v,
        underline: () => underline,
        setUnderline: (v) => underline = v,
        strikethrough: () => strikethrough,
        setStrikethrough: (v) => strikethrough = v,
        spans: spans,
        active: active,
      );
      last = m.end;
    }

    if (last < src.length) {
      spans.add(TextSpan(text: src.substring(last), style: active()));
    }
    if (spans.isEmpty) {
      spans.add(TextSpan(text: src, style: base));
    }
    return spans;
  }

  static void _applyMarker(
    String token, {
    required String imageLabel,
    required String audioLabel,
    required String taskLabel,
    required List<Color> colors,
    required List<double> sizes,
    required List<String?> fonts,
    required List<Color> highlights,
    required bool Function() bold,
    required void Function(bool) setBold,
    required bool Function() italic,
    required void Function(bool) setItalic,
    required bool Function() underline,
    required void Function(bool) setUnderline,
    required bool Function() strikethrough,
    required void Function(bool) setStrikethrough,
    required List<InlineSpan> spans,
    required TextStyle Function() active,
  }) {
    if (token == '[img]') {
      spans.add(_chip(imageLabel, const Color(0xFF1565C0), active()));
      return;
    }
    if (token == '[aud]') {
      spans.add(_chip(audioLabel, const Color(0xFF6A1B9A), active()));
      return;
    }
    if (token.startsWith('[todo:')) {
      final raw = token.substring(6, token.length - 1);
      final label = raw.startsWith('✓') ? '✓ ${raw.substring(1)}' : raw;
      spans.add(_chip(label.isEmpty ? taskLabel : label, const Color(0xFF2E7D32), active()));
      return;
    }
    if (token.startsWith('[/')) {
      final kind = token.substring(2, token.length - 1);
      switch (kind) {
        case 'c':
          if (colors.isNotEmpty) colors.removeLast();
        case 's':
          if (sizes.isNotEmpty) sizes.removeLast();
        case 'f':
          if (fonts.isNotEmpty) fonts.removeLast();
        case 'bg':
          if (highlights.isNotEmpty) highlights.removeLast();
        case 'b':
          setBold(false);
        case 'i':
          setItalic(false);
        case 'u':
          setUnderline(false);
        case 'd':
          setStrikethrough(false);
      }
      return;
    }
    if (token == '[b]') {
      setBold(true);
      return;
    }
    if (token == '[i]') {
      setItalic(true);
      return;
    }
    if (token == '[u]') {
      setUnderline(true);
      return;
    }
    if (token == '[d]') {
      setStrikethrough(true);
      return;
    }

    final inner = token.substring(1, token.length - 1);
    final colon = inner.indexOf(':');
    if (colon <= 0) return;
    final kind = inner.substring(0, colon);
    final val = inner.substring(colon + 1);

    switch (kind) {
      case 'c':
        final c = parseHexColor(val.startsWith('#') ? val : '#$val');
        if (c != null) colors.add(c);
      case 's':
        final sz = double.tryParse(val);
        if (sz != null) sizes.add(sz);
      case 'f':
        final normalized = AppFonts.normalize(val);
        fonts.add(normalized == 'System' ? null : normalized);
      case 'bg':
        final c = parseHexColor(val.startsWith('#') ? val : '#$val');
        if (c != null) highlights.add(c);
    }
  }

  static TextSpan _chip(String label, Color color, TextStyle base) {
    final display = _truncate(label, 16);
    return TextSpan(
      text: '[$display]',
      style: base.copyWith(
        fontSize: (base.fontSize ?? 14) * 0.9,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  static String _truncate(String text, int maxLen) {
    if (text.length <= maxLen) return text;
    return '${text.substring(0, maxLen)}…';
  }
}
