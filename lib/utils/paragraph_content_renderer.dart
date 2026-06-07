import 'package:flutter/material.dart';
import '../models/inline_text_style.dart';
import '../models/paragraph_line_style.dart';
import 'color_utils.dart';
import 'app_fonts.dart';
import 'inline_style_codec.dart';
import 'paragraph_style_codec.dart';

class ParagraphContentRenderer {
  static final _mediaMarkers = RegExp(r'\[(image|audio|img|aud)(:[^\]]*)?\]');
  static final _todoMarkers = RegExp(r'\[todo:[^\]]*\]');
  static final _residualMarkers = RegExp(r'\[[^\]]*\]');

  static Widget buildSelectableBlock(String raw, TextStyle base) {
    if (raw.isEmpty) return const SizedBox.shrink();

    final para = ParagraphStyleCodec.decodeLines(raw);
    final markedNoMedia = para.plain
        .replaceAll(_mediaMarkers, '')
        .replaceAll(_todoMarkers, '');
    final inline = _decodeInline(markedNoMedia);
    final lines = inline.plain.split('\n');

    var offset = 0;
    final children = <Widget>[];
    for (var i = 0; i < lines.length; i++) {
      if (i > 0) children.add(const SizedBox(height: 4));
      children.add(
        _lineWidget(
          lines[i],
          _spansForRange(inline.spans, offset, offset + lines[i].length),
          para.lineStyles[i],
          base,
        ),
      );
      offset += lines[i].length;
      if (i < lines.length - 1) offset += 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  static TextSpan buildPreviewSpan(String stored, TextStyle base) {
    if (stored.isEmpty) return TextSpan(text: '', style: _withHeight(base));

    final para = ParagraphStyleCodec.decodeLines(stored);
    final markedNoMedia = para.plain
        .replaceAll(_mediaMarkers, '')
        .replaceAll(_todoMarkers, '');
    final inline = _decodeInline(markedNoMedia);
    if (inline.plain.trim().isEmpty) {
      return TextSpan(text: '', style: _withHeight(base));
    }

    final children = <InlineSpan>[];
    final lines = inline.plain.split('\n');
    var offset = 0;
    for (var i = 0; i < lines.length; i++) {
      if (i > 0) children.add(TextSpan(text: '\n', style: _withHeight(base)));

      final paraStyle = para.lineStyles[i];
      final quote = paraStyle?.quote == true;
      final lineBase = quote ? _quoteBaseStyle(base) : base;

      if (quote) {
        children.add(TextSpan(
          text: '▌ ',
          style: lineBase.copyWith(fontWeight: FontWeight.w300),
        ));
      }

      final line = lines[i]
          .replaceAll(_mediaMarkers, '')
          .replaceAll(_todoMarkers, '')
          .replaceAll(_residualMarkers, '');
      if (line.isNotEmpty) {
        children.addAll(
          _spansFromPlainAndStyles(
            line,
            _spansForRange(inline.spans, offset, offset + lines[i].length),
            lineBase,
          ),
        );
      }
      offset += lines[i].length;
      if (i < lines.length - 1) offset += 1;
    }

    if (children.isEmpty) return TextSpan(text: '', style: _withHeight(base));
    return TextSpan(children: children);
  }

  static ({String plain, List<InlineStyleSpan> spans}) _decodeInline(String marked) {
    final decoded = InlineStyleCodec.decode(marked);
    return (plain: decoded.plain, spans: decoded.spans);
  }

  static List<InlineStyleSpan> _spansForRange(
    List<InlineStyleSpan> spans,
    int rangeStart,
    int rangeEnd,
  ) {
    if (rangeStart >= rangeEnd) return const [];

    final local = <InlineStyleSpan>[];
    for (final span in spans) {
      if (span.end <= rangeStart || span.start >= rangeEnd) continue;
      final start = span.start < rangeStart ? rangeStart : span.start;
      final end = span.end > rangeEnd ? rangeEnd : span.end;
      if (start >= end) continue;
      local.add(span.copyWith(start: start - rangeStart, end: end - rangeStart));
    }
    return local;
  }

  static Widget _lineWidget(
    String line,
    List<InlineStyleSpan> spans,
    ParagraphLineStyle? para,
    TextStyle base,
  ) {
    final quote = para?.quote == true;
    final align = _toTextAlign(para?.align ?? 'l');
    final lineBase = quote ? _quoteBaseStyle(base) : base;

    final cleaned = line
        .replaceAll(_mediaMarkers, '')
        .replaceAll(_todoMarkers, '')
        .replaceAll(_residualMarkers, '');

    final rich = SelectableText.rich(
      TextSpan(children: _spansFromPlainAndStyles(cleaned, spans, lineBase)),
      textAlign: align,
    );

    Widget child = rich;
    if (quote) {
      child = Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.08),
          border: Border(left: BorderSide(color: Colors.grey.shade400, width: 3)),
        ),
        child: rich,
      );
    }

    if (align == TextAlign.center) {
      return Align(alignment: Alignment.center, child: child);
    }
    if (align == TextAlign.right) {
      return Align(alignment: Alignment.centerRight, child: child);
    }
    return child;
  }

  static TextStyle _quoteBaseStyle(TextStyle base) {
    return base.copyWith(
      fontStyle: FontStyle.italic,
      color: (base.color)?.withValues(alpha: 0.82),
      backgroundColor: const Color(0xFFB0BEC5).withValues(alpha: 0.22),
    );
  }

  static List<InlineSpan> _spansFromPlainAndStyles(
    String plain,
    List<InlineStyleSpan> spans,
    TextStyle base,
  ) {
    if (plain.isEmpty) {
      return [TextSpan(text: '', style: _withHeight(base))];
    }
    if (spans.isEmpty) {
      return [TextSpan(text: plain, style: _withHeight(base))];
    }

    final breakpoints = <int>{0, plain.length};
    for (final s in spans) {
      if (s.start < s.end) {
        breakpoints.add(s.start.clamp(0, plain.length));
        breakpoints.add(s.end.clamp(0, plain.length));
      }
    }
    final pts = breakpoints.toList()..sort();

    final result = <InlineSpan>[];
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i];
      final b = pts[i + 1];
      if (a >= b) continue;
      result.add(TextSpan(
        text: plain.substring(a, b),
        style: _styleForRange(spans, a, b, base),
      ));
    }
    return result.isEmpty ? [TextSpan(text: plain, style: _withHeight(base))] : result;
  }

  static TextStyle _styleForRange(
    List<InlineStyleSpan> spans,
    int start,
    int end,
    TextStyle base,
  ) {
    final mid = (start + end) ~/ 2;
    String? color;
    double? fontSize;
    String? fontFamily;
    bool? bold;
    bool? italic;
    bool? underline;
    bool? strikethrough;
    String? highlightColor;

    for (final span in spans) {
      if (mid >= span.start && mid < span.end) {
        color ??= span.color;
        fontSize ??= span.fontSize;
        fontFamily ??= span.fontFamily;
        bold ??= span.bold;
        italic ??= span.italic;
        underline ??= span.underline;
        strikethrough ??= span.strikethrough;
        highlightColor ??= span.highlightColor;
      }
    }

    var style = _withHeight(base);
    if (color != null) {
      final c = parseHexColor(color);
      if (c != null) style = style.copyWith(color: c);
    }
    if (fontSize != null) style = style.copyWith(fontSize: fontSize);
    if (fontFamily != null && fontFamily != 'System') {
      style = AppFonts.applyToStyle(fontFamily, style);
    }
    if (bold == true) style = style.copyWith(fontWeight: FontWeight.w700);
    if (italic == true) style = style.copyWith(fontStyle: FontStyle.italic);
    if (highlightColor != null) {
      final bg = parseHexColor(highlightColor);
      if (bg != null) style = style.copyWith(backgroundColor: bg);
    }

    final decorations = <TextDecoration>[];
    if (underline == true) decorations.add(TextDecoration.underline);
    if (strikethrough == true) decorations.add(TextDecoration.lineThrough);
    if (decorations.isNotEmpty) {
      style = style.copyWith(
        decoration: TextDecoration.combine(decorations),
        decorationColor: style.color,
      );
    }
    return style;
  }

  static TextStyle _withHeight(TextStyle base) => base.copyWith(height: base.height ?? 1.7);

  static TextAlign _toTextAlign(String align) {
    return switch (align) {
      'c' => TextAlign.center,
      'r' => TextAlign.right,
      'j' => TextAlign.justify,
      _ => TextAlign.left,
    };
  }
}
