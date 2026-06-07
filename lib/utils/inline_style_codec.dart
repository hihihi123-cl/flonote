import '../models/inline_text_style.dart';
import 'app_fonts.dart';

class InlineStyleCodec {
  static final _markerRe = RegExp(
    r'\[(bg|c|s|f):([^\]]+)\]'
    r'|\[(b|i|u|d)\]'
    r'|\[/(bg|c|s|f|b|i|u|d)\]',
  );

  static ({String plain, List<InlineStyleSpan> spans}) decode(String marked) {
    if (marked.isEmpty) return (plain: '', spans: <InlineStyleSpan>[]);

    final plain = StringBuffer();
    final spans = <InlineStyleSpan>[];

    final colorOpens = <({int start, String value})>[];
    final sizeOpens = <({int start, double value})>[];
    final fontOpens = <({int start, String? value})>[];
    final highlightOpens = <({int start, String value})>[];
    final boolOpens = <({int start, String kind})>[];

    var plainPos = 0;
    var last = 0;

    for (final m in _markerRe.allMatches(marked)) {
      if (m.start > last) {
        final chunk = marked.substring(last, m.start);
        plain.write(chunk);
        plainPos += chunk.length;
      }

      final token = m.group(0)!;
      if (token.startsWith('[/')) {
        final kind = m.group(4);
        if (kind == 'c' && colorOpens.isNotEmpty) {
          final open = colorOpens.removeLast();
          spans.add(InlineStyleSpan(start: open.start, end: plainPos, color: open.value));
        } else if (kind == 's' && sizeOpens.isNotEmpty) {
          final open = sizeOpens.removeLast();
          spans.add(InlineStyleSpan(start: open.start, end: plainPos, fontSize: open.value));
        } else if (kind == 'f' && fontOpens.isNotEmpty) {
          final open = fontOpens.removeLast();
          spans.add(InlineStyleSpan(start: open.start, end: plainPos, fontFamily: open.value));
        } else if (kind == 'bg' && highlightOpens.isNotEmpty) {
          final open = highlightOpens.removeLast();
          spans.add(InlineStyleSpan(start: open.start, end: plainPos, highlightColor: open.value));
        } else if (kind == 'b' && boolOpens.isNotEmpty) {
          final open = boolOpens.removeLast();
          if (open.kind == 'b') spans.add(InlineStyleSpan(start: open.start, end: plainPos, bold: true));
        } else if (kind == 'i' && boolOpens.isNotEmpty) {
          final open = boolOpens.removeLast();
          if (open.kind == 'i') spans.add(InlineStyleSpan(start: open.start, end: plainPos, italic: true));
        } else if (kind == 'u' && boolOpens.isNotEmpty) {
          final open = boolOpens.removeLast();
          if (open.kind == 'u') spans.add(InlineStyleSpan(start: open.start, end: plainPos, underline: true));
        } else if (kind == 'd' && boolOpens.isNotEmpty) {
          final open = boolOpens.removeLast();
          if (open.kind == 'd') spans.add(InlineStyleSpan(start: open.start, end: plainPos, strikethrough: true));
        }
      } else if (token == '[b]' || token == '[i]' || token == '[u]' || token == '[d]') {
        boolOpens.add((start: plainPos, kind: token[1]));
      } else {
        final kind = m.group(1);
        final val = m.group(2) ?? '';
        if (kind == 'c') {
          final hex = val.startsWith('#') ? val : '#$val';
          colorOpens.add((start: plainPos, value: hex));
        } else if (kind == 's') {
          final sz = double.tryParse(val);
          if (sz != null) sizeOpens.add((start: plainPos, value: sz));
        } else if (kind == 'f') {
          final font = AppFonts.normalize(val);
          fontOpens.add((start: plainPos, value: font == 'System' ? null : font));
        } else if (kind == 'bg') {
          final hex = val.startsWith('#') ? val : '#$val';
          highlightOpens.add((start: plainPos, value: hex));
        }
      }
      last = m.end;
    }

    if (last < marked.length) {
      plain.write(marked.substring(last));
    }

    return (plain: plain.toString(), spans: spans);
  }

  static String encode(String plain, List<InlineStyleSpan> spans) {
    if (plain.isEmpty) return plain;
    if (spans.isEmpty) return plain;

    final breakpoints = <int>{0, plain.length};
    for (var i = 0; i < plain.length; i++) {
      if (plain[i] == '\n') {
        breakpoints.add(i);
        breakpoints.add(i + 1);
      }
    }
    for (final s in spans) {
      if (s.start < s.end) {
        breakpoints.add(s.start.clamp(0, plain.length));
        breakpoints.add(s.end.clamp(0, plain.length));
      }
    }
    final pts = breakpoints.toList()..sort();

    final buf = StringBuffer();
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i];
      final b = pts[i + 1];
      if (a >= b) continue;
      final slice = plain.substring(a, b);
      buf.write(_wrapSlice(slice, _mergedStyle(spans, a, b)));
    }
    return buf.toString();
  }

  static InlineStyleSpan _mergedStyle(List<InlineStyleSpan> spans, int start, int end) {
    final mid = (start + end) ~/ 2;
    String? color;
    double? fontSize;
    String? fontFamily;
    bool? bold;
    bool? italic;
    bool? underline;
    bool? strikethrough;
    String? highlightColor;
    for (final sp in spans) {
      if (mid >= sp.start && mid < sp.end) {
        color ??= sp.color;
        fontSize ??= sp.fontSize;
        fontFamily ??= sp.fontFamily;
        bold ??= sp.bold;
        italic ??= sp.italic;
        underline ??= sp.underline;
        strikethrough ??= sp.strikethrough;
        highlightColor ??= sp.highlightColor;
      }
    }
    return InlineStyleSpan(
      start: start,
      end: end,
      color: color,
      fontSize: fontSize,
      fontFamily: fontFamily,
      bold: bold,
      italic: italic,
      underline: underline,
      strikethrough: strikethrough,
      highlightColor: highlightColor,
    );
  }

  static String _wrapSlice(String slice, InlineStyleSpan style) {
    var out = slice;
    if (style.fontFamily != null && style.fontFamily != 'System') {
      out = '[f:${style.fontFamily}]$out[/f]';
    }
    if (style.fontSize != null) {
      out = '[s:${style.fontSize!.round()}]$out[/s]';
    }
    if (style.color != null) {
      final hex = style.color!.startsWith('#') ? style.color! : '#${style.color}';
      out = '[c:$hex]$out[/c]';
    }
    if (style.bold == true) out = '[b]$out[/b]';
    if (style.italic == true) out = '[i]$out[/i]';
    if (style.underline == true) out = '[u]$out[/u]';
    if (style.strikethrough == true) out = '[d]$out[/d]';
    if (style.highlightColor != null) {
      final hex = style.highlightColor!.startsWith('#') ? style.highlightColor! : '#${style.highlightColor}';
      out = '[bg:$hex]$out[/bg]';
    }
    return out;
  }

  static String spansFingerprint(List<InlineStyleSpan> spans) {
    return spans
        .map((s) => '${s.start}-${s.end}:${s.color}:${s.fontSize}:${s.fontFamily}:'
            '${s.bold}:${s.italic}:${s.underline}:${s.strikethrough}:${s.highlightColor}')
        .join('|');
  }
}
