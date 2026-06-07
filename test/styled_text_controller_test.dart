import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flonote/models/inline_text_style.dart';
import 'package:flonote/models/paragraph_line_style.dart';
import 'package:flonote/widgets/styled_text_controller.dart';

void main() {
  test('enter at end keeps paragraph style on current line', () {
    final controller = StyledTextController(
      text: 'hello',
      lineStyles: {0: const ParagraphLineStyle(quote: true)},
    );

    controller.value = const TextEditingValue(
      text: 'hello\n',
      selection: TextSelection.collapsed(offset: 6),
    );

    expect(controller.lineStyles[0]?.quote, isTrue);
    expect(controller.lineStyles.containsKey(1), isFalse);
  });

  test('enter at end keeps inline style on current line only', () {
    final controller = StyledTextController(
      text: 'hello',
      spans: [const InlineStyleSpan(start: 0, end: 5, bold: true)],
    );

    controller.value = const TextEditingValue(
      text: 'hello\n',
      selection: TextSelection.collapsed(offset: 6),
    );

    expect(controller.spans.length, 1);
    expect(controller.spans.first.start, 0);
    expect(controller.spans.first.end, 5);
    expect(controller.spans.first.bold, isTrue);
  });

  test('enter in middle splits inline style before cursor only', () {
    final controller = StyledTextController(
      text: 'hello',
      spans: [const InlineStyleSpan(start: 0, end: 5, bold: true)],
    );

    controller.value = const TextEditingValue(
      text: 'hel\nlo',
      selection: TextSelection.collapsed(offset: 4),
    );

    expect(controller.spans.length, 1);
    expect(controller.spans.first.start, 0);
    expect(controller.spans.first.end, 3);
    expect(controller.spans.first.bold, isTrue);
    expect(controller.lineStyles.containsKey(1), isFalse);
  });

  test('enter at line start moves paragraph style with content', () {
    final controller = StyledTextController(
      text: 'a\nworld',
      lineStyles: {1: const ParagraphLineStyle(quote: true, align: 'c')},
    );

    controller.value = const TextEditingValue(
      text: 'a\n\nworld',
      selection: TextSelection.collapsed(offset: 3),
    );

    expect(controller.lineStyles.containsKey(0), isFalse);
    expect(controller.lineStyles[2]?.quote, isTrue);
    expect(controller.lineStyles[2]?.align, 'c');
  });

  test('typing at end of bold run extends bold style', () {
    final controller = StyledTextController(
      text: 'hello',
      spans: [const InlineStyleSpan(start: 0, end: 5, bold: true)],
    );

    controller.value = const TextEditingValue(
      text: 'hello!',
      selection: TextSelection.collapsed(offset: 6),
    );

    expect(controller.spans.length, 1);
    expect(controller.spans.first.start, 0);
    expect(controller.spans.first.end, 6);
    expect(controller.spans.first.bold, isTrue);
  });

  test('typing after newline does not extend inline style', () {
    final controller = StyledTextController(
      text: 'hello',
      spans: [const InlineStyleSpan(start: 0, end: 5, bold: true)],
    );

    controller.value = const TextEditingValue(
      text: 'hello\nx',
      selection: TextSelection.collapsed(offset: 7),
    );

    expect(controller.spans.length, 1);
    expect(controller.spans.first.end, 5);
  });

  test('typing inside bold run keeps tail styled', () {
    final controller = StyledTextController(
      text: 'hello',
      spans: [const InlineStyleSpan(start: 0, end: 5, bold: true)],
    );

    controller.value = const TextEditingValue(
      text: 'helXlo',
      selection: TextSelection.collapsed(offset: 4),
    );

    expect(controller.spans.length, 1);
    expect(controller.spans.first.start, 0);
    expect(controller.spans.first.end, 6);
    expect(controller.spans.first.bold, isTrue);
  });

  test('format brush captures format from cursor without selection', () {
    final controller = StyledTextController(
      text: 'hello world',
      spans: [const InlineStyleSpan(start: 0, end: 5, bold: true, color: '#FFFF0000')],
    );

    controller.value = const TextEditingValue(
      text: 'hello world',
      selection: TextSelection.collapsed(offset: 3),
    );
    expect(controller.captureFormatFromSelection(), isTrue);
    expect(controller.hasCopiedFormat, isTrue);
  });

  test('deleting on block marker line keeps cursor on same line', () {
    void expectMarkerLineDelete({
      required String marker,
      required String partial,
      required int partialCursor,
    }) {
      final controller = StyledTextController(text: 'hello\n$marker\nworld');

      controller.value = TextEditingValue(
        text: 'hello\n$partial\nworld',
        selection: TextSelection.collapsed(offset: partialCursor),
      );
      expect(controller.text, 'hello\nworld');
      expect(controller.selection.baseOffset, 6);

      controller.text = 'hello\n$marker\nworld';
      controller.value = TextEditingValue(
        text: 'hello\n\nworld',
        selection: const TextSelection.collapsed(offset: 7),
      );
      expect(controller.text, 'hello\nworld');
      expect(controller.selection.baseOffset, 6);
    }

    expectMarkerLineDelete(marker: '[aud]', partial: '[au]', partialCursor: 10);
    expectMarkerLineDelete(marker: '[img]', partial: '[im]', partialCursor: 10);
    expectMarkerLineDelete(
      marker: '[todo:buy milk]',
      partial: '[todo:buy',
      partialCursor: 15,
    );
  });

  test('format brush copies and applies inline and paragraph styles', () {
    final controller = StyledTextController(
      text: 'aa\nbb',
      spans: [const InlineStyleSpan(start: 0, end: 2, bold: true, color: '#FFFF0000')],
      lineStyles: {0: const ParagraphLineStyle(quote: true)},
    );

    controller.value = const TextEditingValue(
      text: 'aa\nbb',
      selection: TextSelection(baseOffset: 0, extentOffset: 2),
    );
    expect(controller.captureFormatFromSelection(), isTrue);
    expect(controller.hasCopiedFormat, isTrue);

    controller.value = const TextEditingValue(
      text: 'aa\nbb',
      selection: TextSelection(baseOffset: 3, extentOffset: 5),
    );
    expect(controller.applyCopiedFormatToSelection(), isTrue);
    expect(controller.spans.any((s) => s.bold == true && s.start == 3), isTrue);
    expect(controller.lineStyles[1]?.quote, isTrue);
  });
}
