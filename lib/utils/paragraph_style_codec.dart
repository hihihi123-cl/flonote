import '../models/paragraph_line_style.dart';

class ParagraphStyleCodec {
  static final _lineMarkerRe = RegExp(r'^\[(pq|pa:l|pa:c|pa:r|pa:j)\]');

  static ({String plain, Map<int, ParagraphLineStyle> lineStyles}) decodeLines(String text) {
    if (text.isEmpty) return (plain: '', lineStyles: <int, ParagraphLineStyle>{});

    final lines = text.split('\n');
    final plainLines = <String>[];
    final styles = <int, ParagraphLineStyle>{};

    for (var i = 0; i < lines.length; i++) {
      var line = lines[i];
      var quote = false;
      var align = 'l';

      while (_lineMarkerRe.hasMatch(line)) {
        final m = _lineMarkerRe.matchAsPrefix(line)!;
        final token = m.group(1)!;
        line = line.substring(m.group(0)!.length);
        switch (token) {
          case 'pq':
            quote = true;
          case 'pa:l':
            align = 'l';
          case 'pa:c':
            align = 'c';
          case 'pa:r':
            align = 'r';
          case 'pa:j':
            align = 'j';
        }
      }

      if (quote || align != 'l') {
        styles[i] = ParagraphLineStyle(quote: quote, align: align);
      }
      plainLines.add(line);
    }

    return (plain: plainLines.join('\n'), lineStyles: styles);
  }

  static String encodeLines(String text, Map<int, ParagraphLineStyle> lineStyles) {
    if (text.isEmpty) return '';
    final lines = text.split('\n');
    final buf = StringBuffer();
    for (var i = 0; i < lines.length; i++) {
      if (i > 0) buf.write('\n');
      final style = lineStyles[i];
      if (style != null && !style.isDefault) {
        if (style.quote) buf.write('[pq]');
        if (style.align == 'c') {
          buf.write('[pa:c]');
        } else if (style.align == 'r') {
          buf.write('[pa:r]');
        } else if (style.align == 'j') {
          buf.write('[pa:j]');
        }
      }
      buf.write(lines[i]);
    }
    return buf.toString();
  }

  static String stripLineMarkers(String text) => decodeLines(text).plain;
}
