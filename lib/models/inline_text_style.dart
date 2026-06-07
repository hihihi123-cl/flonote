class InlineStyleSpan {
  final int start;
  final int end;
  final String? color;
  final double? fontSize;
  final String? fontFamily;
  final bool? bold;
  final bool? italic;
  final bool? underline;
  final bool? strikethrough;
  final String? highlightColor;

  const InlineStyleSpan({
    required this.start,
    required this.end,
    this.color,
    this.fontSize,
    this.fontFamily,
    this.bold,
    this.italic,
    this.underline,
    this.strikethrough,
    this.highlightColor,
  });

  bool get isEmpty =>
      color == null &&
      fontSize == null &&
      fontFamily == null &&
      bold != true &&
      italic != true &&
      underline != true &&
      strikethrough != true &&
      highlightColor == null;

  InlineStyleSpan copyWith({
    int? start,
    int? end,
    String? color,
    double? fontSize,
    String? fontFamily,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    String? highlightColor,
    bool clearColor = false,
    bool clearFontSize = false,
    bool clearFontFamily = false,
    bool clearBold = false,
    bool clearItalic = false,
    bool clearUnderline = false,
    bool clearStrikethrough = false,
    bool clearHighlight = false,
  }) {
    return InlineStyleSpan(
      start: start ?? this.start,
      end: end ?? this.end,
      color: clearColor ? null : (color ?? this.color),
      fontSize: clearFontSize ? null : (fontSize ?? this.fontSize),
      fontFamily: clearFontFamily ? null : (fontFamily ?? this.fontFamily),
      bold: clearBold ? null : (bold ?? this.bold),
      italic: clearItalic ? null : (italic ?? this.italic),
      underline: clearUnderline ? null : (underline ?? this.underline),
      strikethrough: clearStrikethrough ? null : (strikethrough ?? this.strikethrough),
      highlightColor: clearHighlight ? null : (highlightColor ?? this.highlightColor),
    );
  }
}
