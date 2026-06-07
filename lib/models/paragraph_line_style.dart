class ParagraphLineStyle {
  final bool quote;
  final String align;

  const ParagraphLineStyle({this.quote = false, this.align = 'l'});

  ParagraphLineStyle copyWith({bool? quote, String? align}) {
    return ParagraphLineStyle(
      quote: quote ?? this.quote,
      align: align ?? this.align,
    );
  }

  bool get isDefault => !quote && align == 'l';
}
