import 'paragraph_line_style.dart';

class CopiedTextFormat {
  final String? color;
  final double? fontSize;
  final String? fontFamily;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final String? highlightColor;
  final ParagraphLineStyle paragraph;

  const CopiedTextFormat({
    this.color,
    this.fontSize,
    this.fontFamily,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.highlightColor,
    this.paragraph = const ParagraphLineStyle(),
  });

  bool get hasInlineStyle =>
      color != null ||
      fontSize != null ||
      fontFamily != null ||
      bold ||
      italic ||
      underline ||
      strikethrough ||
      highlightColor != null;
}
