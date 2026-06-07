import 'package:flutter/material.dart';

class AppFontOption {
  const AppFontOption({
    required this.id,
    required this.labelZh,
    required this.labelEn,
    this.family,
  });

  final String id;
  final String labelZh;
  final String labelEn;

  final String? family;
}

class AppFonts {
  AppFonts._();

  static const options = <AppFontOption>[
    AppFontOption(id: 'System', labelZh: '系统默认', labelEn: 'System'),
    AppFontOption(id: 'serif', labelZh: '衬线体', labelEn: 'Serif', family: 'serif'),
    AppFontOption(id: 'monospace', labelZh: '等宽体', labelEn: 'Mono', family: 'monospace'),
    AppFontOption(id: 'sans-serif', labelZh: '无衬线体', labelEn: 'Sans Serif', family: 'sans-serif'),
    AppFontOption(id: 'ZCOOLXiaoWei', labelZh: '小薇体', labelEn: 'XiaoWei', family: 'ZCOOLXiaoWei'),
    AppFontOption(id: 'MaShanZheng', labelZh: '马善政楷', labelEn: 'Ma Shan Zheng', family: 'MaShanZheng'),
    AppFontOption(id: 'LongCang', labelZh: '龙藏体', labelEn: 'Long Cang', family: 'LongCang'),
  ];

  static final Map<String, AppFontOption> _byId = {
    for (final option in options) option.id: option,
  };

  static AppFontOption? optionFor(String? id) {
    if (id == null || id.isEmpty) return null;
    return _byId[id];
  }

  static String normalize(String fontName) {
    final trimmed = fontName.trim();
    if (trimmed.isEmpty) return 'System';

    final lower = trimmed.toLowerCase();
    if (lower == 'system') return 'System';

    for (final option in options) {
      if (option.id.toLowerCase() == lower) return option.id;
    }

    switch (lower) {
      case 'serif':
        return 'serif';
      case 'mono':
      case 'monospace':
        return 'monospace';
      case 'sans':
      case 'sans-serif':
        return 'sans-serif';
      default:
        return trimmed;
    }
  }

  static String label(AppFontOption option, bool isZh) => isZh ? option.labelZh : option.labelEn;

  static String labelForLocale(Locale locale, AppFontOption option) =>
      label(option, locale.languageCode == 'zh');

  static TextStyle previewStyle(AppFontOption option, TextStyle base) {
    return applyToStyle(option.id, base);
  }

  static TextStyle applyToStyle(String? fontId, TextStyle base) {
    if (fontId == null || fontId == 'System') return base;

    final option = optionFor(fontId);
    final family = option?.family ?? fontId;
    return base.copyWith(fontFamily: family);
  }
}
