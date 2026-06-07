import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flonote/models/inline_text_style.dart';
import 'package:flonote/models/paragraph_line_style.dart';
import 'package:flonote/utils/inline_style_codec.dart';
import 'package:flonote/utils/paragraph_content_renderer.dart';
import 'package:flonote/utils/paragraph_style_codec.dart';

String _collectSpanText(TextSpan span) {
  final buf = StringBuffer();
  if (span.text != null) buf.write(span.text);
  for (final child in span.children ?? const <InlineSpan>[]) {
    if (child is TextSpan) buf.write(_collectSpanText(child));
  }
  return buf.toString();
}

void main() {
  test('renders cross-line bold in preview and detail blocks', () {
    const plain = 'hello\nworld';
    final encoded = InlineStyleCodec.encode(
      plain,
      [const InlineStyleSpan(start: 0, end: 11, bold: true)],
    );
    final stored = ParagraphStyleCodec.encodeLines(encoded, const {});

    final preview = ParagraphContentRenderer.buildPreviewSpan(
      stored,
      const TextStyle(fontSize: 14, color: Colors.black),
    );

    final boldChildren = preview.children!
        .whereType<TextSpan>()
        .where((span) => span.style?.fontWeight == FontWeight.w700)
        .toList();
    expect(boldChildren.length, greaterThanOrEqualTo(2));
    expect(boldChildren.map((s) => s.text).join(), contains('hello'));
    expect(boldChildren.map((s) => s.text).join(), contains('world'));

    final block = ParagraphContentRenderer.buildSelectableBlock(
      stored,
      const TextStyle(fontSize: 14, color: Colors.black),
    );
    expect(block, isA<Column>());
  });

  test('preview preserves line breaks and multi-line quote', () {
    const plain = 'line one\nline two';
    final stored = ParagraphStyleCodec.encodeLines(
      plain,
      {
        0: const ParagraphLineStyle(quote: true),
        1: const ParagraphLineStyle(quote: true),
      },
    );

    final preview = ParagraphContentRenderer.buildPreviewSpan(
      stored,
      const TextStyle(fontSize: 14, color: Colors.black, height: 1.5),
    );

    final text = _collectSpanText(preview);
    expect(text, contains('\n'));
    expect(text, contains('line one'));
    expect(text, contains('line two'));
    expect(text, contains('▌'));
  });

  test('renders paragraph quote and inline color together', () {
    const plain = 'quoted text';
    final encoded = InlineStyleCodec.encode(
      plain,
      [const InlineStyleSpan(start: 0, end: 11, color: '#FFFF0000')],
    );
    final stored = ParagraphStyleCodec.encodeLines(
      encoded,
      {0: const ParagraphLineStyle(quote: true, align: 'c')},
    );

    final preview = ParagraphContentRenderer.buildPreviewSpan(
      stored,
      const TextStyle(fontSize: 14, color: Colors.black),
    );
    final spans = preview.children!.whereType<TextSpan>().toList();
    expect(spans.any((span) => span.text == '▌ '), isTrue);
    expect(
      spans.any((span) => span.style?.fontStyle == FontStyle.italic),
      isTrue,
    );
    expect(
      spans.any((span) => span.style?.color == const Color(0xFFFF0000)),
      isTrue,
    );

    final block = ParagraphContentRenderer.buildSelectableBlock(
      stored,
      const TextStyle(fontSize: 14, color: Colors.black),
    );
    expect(block, isA<Column>());
  });
}
