import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/theme_provider.dart';
import '../../utils/app_fonts.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/color_utils.dart';
import '../../utils/theme.dart';
import '../labeled_icon_button.dart';

typedef OnApplyInlineStyle = void Function({
  String? fontFamily,
  double? fontSize,
  double? fontSizeDelta,
  String? textColor,
  String? highlightColor,
  bool? bold,
  bool? italic,
  bool? underline,
  bool? strikethrough,
  bool clearFormatting,
});

typedef OnBackgroundChanged = void Function({
  String? backgroundColor,
  String? backgroundImage,
});

class EditorFormatToolbar extends StatelessWidget {
  final bool hasSelection;
  final double fontSize;
  final String? backgroundColor;
  final String? backgroundImage;
  final bool isRecording;
  final bool showLineNumbers;
  final VoidCallback onRememberSelection;
  final OnApplyInlineStyle onApplyInlineStyle;
  final OnBackgroundChanged onBackgroundChanged;
  final VoidCallback onAddTodo;
  final VoidCallback onPickImage;
  final VoidCallback onAudioPressed;
  final VoidCallback onEmoji;
  final VoidCallback onToggleLineNumbers;
  final VoidCallback onToggleQuote;
  final void Function(String align) onSetParagraphAlign;
  final VoidCallback onFormatPanelOpened;
  final VoidCallback onFormatPanelClosed;
  final VoidCallback onDismissKeyboard;
  final bool formatBrushActive;
  final VoidCallback onFormatBrush;

  const EditorFormatToolbar({
    super.key,
    required this.hasSelection,
    required this.fontSize,
    required this.backgroundColor,
    required this.backgroundImage,
    required this.isRecording,
    required this.showLineNumbers,
    required this.onRememberSelection,
    required this.onApplyInlineStyle,
    required this.onBackgroundChanged,
    required this.onAddTodo,
    required this.onPickImage,
    required this.onAudioPressed,
    required this.onEmoji,
    required this.onToggleLineNumbers,
    required this.onToggleQuote,
    required this.onSetParagraphAlign,
    required this.onFormatPanelOpened,
    required this.onFormatPanelClosed,
    required this.onDismissKeyboard,
    required this.formatBrushActive,
    required this.onFormatBrush,
  });

  static const _textColors = [
    Color(0xFF000000), Color(0xFFB71C1C), Color(0xFFE65100), Color(0xFFF9A825),
    Color(0xFF2E7D32), Color(0xFF00695C), Color(0xFF1565C0), Color(0xFF4527A0),
    Color(0xFF6A1B9A), Color(0xFF4E342E), Color(0xFF37474F), Color(0xFFFFFFFF),
  ];

  static const _highlightColors = [
    Color(0xFFFFF9C4), Color(0xFFFFECB3), Color(0xFFFFE0B2), Color(0xFFF8BBD0),
    Color(0xFFE1BEE7), Color(0xFFBBDEFB), Color(0xFFB2DFDB), Color(0xFFC8E6C9),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final showLabels = context.watch<ThemeProvider>().showLabelsBelowIcons;

    return Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      child: Padding(
        padding: EdgeInsets.fromLTRB(6, 4, 6, 4 + bottom),
        child: Row(
          crossAxisAlignment: showLabels ? CrossAxisAlignment.end : CrossAxisAlignment.center,
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: showLabels ? CrossAxisAlignment.end : CrossAxisAlignment.center,
                  children: [
                    _aaEntryBtn(context, l10n),
                    _divider(theme, showLabels),
                    _toolBtn(
                      context,
                      Icons.format_paint_outlined,
                      l10n.formatPainter,
                      formatBrushActive,
                      () {
                        onRememberSelection();
                        onFormatBrush();
                      },
                    ),
                    _divider(theme, showLabels),
                    _toolBtn(context, Icons.format_list_numbered_rounded, l10n.lineNumbers, showLineNumbers, onToggleLineNumbers),
                    _divider(theme, showLabels),
                    _toolBtn(
                      context,
                      Icons.wallpaper_outlined,
                      l10n.backgroundLabel,
                      backgroundColor != null || backgroundImage != null,
                      () {
                        onRememberSelection();
                        _showBackgroundPicker(context);
                      },
                    ),
                    _toolBtn(context, Icons.check_box_outlined, l10n.todoShort, false, onAddTodo),
                    _toolBtn(context, Icons.image_outlined, l10n.photo, false, onPickImage),
                    _toolBtn(
                      context,
                      isRecording ? Icons.stop_circle : Icons.mic_none_rounded,
                      isRecording ? l10n.stop : l10n.recordMic,
                      isRecording,
                      onAudioPressed,
                    ),
                    _toolBtn(context, Icons.emoji_emotions_outlined, l10n.emoji, false, onEmoji),
                  ],
                ),
              ),
            ),
            _toolBtn(context, Icons.keyboard_hide_rounded, l10n.hideKeyboard, false, onDismissKeyboard),
          ],
        ),
      ),
    );
  }

  Widget _aaEntryBtn(BuildContext context, AppLocalizations l10n) {
    final active = hasSelection;
    final color = active ? AppTheme.primaryColor : Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: LabeledIconButton(
        iconWidget: Text(
          'Aa',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.1, color: color),
        ),
        label: l10n.format,
        active: active,
        width: 48,
        onTap: () {
          onRememberSelection();
          if (!hasSelection) onFormatPanelOpened();
          _showAaPanel(context);
        },
      ),
    );
  }

  void _showAaPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final bottom = MediaQuery.paddingOf(ctx).bottom;
        final sheetL10n = AppLocalizations.of(ctx);
        final tabs = [
          sheetL10n.tabStyle,
          sheetL10n.tabSize,
          sheetL10n.tabColor,
          sheetL10n.tabFont,
          sheetL10n.tabParagraph,
          sheetL10n.tabMore,
        ];

        return DefaultTabController(
          length: tabs.length,
          child: Padding(
            padding: EdgeInsets.fromLTRB(0, 12, 0, 12 + bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _handle(theme),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      sheetL10n.textFormatting,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppTheme.primaryColor,
                  unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                  indicatorColor: AppTheme.primaryColor,
                  dividerColor: theme.colorScheme.outline.withValues(alpha: 0.1),
                  labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  tabs: [for (final t in tabs) Tab(text: t)],
                ),
                SizedBox(
                  height: 240,
                  child: TabBarView(
                    children: [
                      _aaStyleTab(ctx, sheetL10n),
                      _AaFormatSizeTab(fontSize: fontSize, onApply: onApplyInlineStyle),
                      _aaColorTab(ctx, sheetL10n, theme),
                      _aaFontTab(ctx, sheetL10n),
                      _aaParagraphTab(ctx, sheetL10n),
                      _aaMoreTab(ctx, sheetL10n),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(onFormatPanelClosed);
  }

  Widget _aaStyleTab(BuildContext context, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _panelBtn(context, Icons.format_bold, l10n.formatBold, () => onApplyInlineStyle(bold: true)),
          _panelBtn(context, Icons.format_italic, l10n.formatItalic, () => onApplyInlineStyle(italic: true)),
          _panelBtn(context, Icons.format_underlined, l10n.formatUnderline, () => onApplyInlineStyle(underline: true)),
          _panelBtn(context, Icons.format_strikethrough, l10n.formatStrikethrough, () => onApplyInlineStyle(strikethrough: true)),
          _panelBtn(context, Icons.format_paint_outlined, l10n.formatPainter, () {
            onRememberSelection();
            onFormatBrush();
          }, active: formatBrushActive),
        ],
      ),
    );
  }

  Widget _aaColorTab(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(l10n.textColorLabel),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(_textColors.length, (i) {
              return GestureDetector(
                onTap: () {
                  if (i == 0 || i == _textColors.length - 1) {
                    onApplyInlineStyle(textColor: '');
                  } else {
                    onApplyInlineStyle(textColor: colorToHex(_textColors[i])!);
                  }
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _textColors[i],
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          _sectionLabel(l10n.highlightLabel),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _highlightColors.map((c) {
              return GestureDetector(
                onTap: () => onApplyInlineStyle(highlightColor: colorToHex(c)!),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
                  ),
                ),
              );
            }).toList(),
          ),
          TextButton(
            onPressed: () => onApplyInlineStyle(highlightColor: ''),
            child: Text(
              l10n.removeHighlight,
              style: const TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aaFontTab(BuildContext context, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      children: AppFonts.options.map((option) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            AppFonts.labelForLocale(l10n.locale, option),
            style: AppFonts.previewStyle(option, const TextStyle(fontSize: 16)),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, size: 20),
          onTap: () => onApplyInlineStyle(fontFamily: option.id),
        );
      }).toList(),
    );
  }

  Widget _aaParagraphTab(BuildContext context, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(l10n.paragraphStyle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _panelBtn(context, Icons.format_quote_rounded, l10n.quote, onToggleQuote),
              _panelBtn(context, Icons.format_align_left_rounded, l10n.alignLeft, () => onSetParagraphAlign('l')),
              _panelBtn(context, Icons.format_align_center_rounded, l10n.alignCenter, () => onSetParagraphAlign('c')),
              _panelBtn(context, Icons.format_align_right_rounded, l10n.alignRight, () => onSetParagraphAlign('r')),
              _panelBtn(context, Icons.format_align_justify_rounded, l10n.alignJustify, () => onSetParagraphAlign('j')),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.paragraphStyleHint,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _aaMoreTab(BuildContext context, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _panelBtn(context, Icons.format_clear, l10n.clearFormatting, () => onApplyInlineStyle(clearFormatting: true)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade600,
      ),
    );
  }

  Widget _panelBtn(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool active = false,
  }) {
    final theme = Theme.of(context);
    final color = active ? AppTheme.primaryColor : theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? AppTheme.primaryColor.withValues(alpha: 0.12)
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
          border: active ? Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.35)) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolBtn(
    BuildContext context,
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: LabeledIconButton(
        icon: icon,
        label: label,
        active: active,
        onTap: onTap,
        width: 48,
      ),
    );
  }

  Widget _divider(ThemeData theme, bool showLabels) {
    return Container(
      width: 1,
      height: showLabels ? 44 : 28,
      margin: EdgeInsets.fromLTRB(4, 0, 4, showLabels ? 4 : 0),
      color: theme.colorScheme.outline.withValues(alpha: 0.12),
    );
  }

  void _showBackgroundPicker(BuildContext context) {
    const bgColors = <Color?>[
      null, Color(0xFFFFFFFF), Color(0xFFFFF8E1), Color(0xFFE3F2FD),
      Color(0xFFE8F5E9), Color(0xFFFCE4EC), Color(0xFFF5F5F5), Color(0xFF424242),
    ];
    final hasImage = backgroundImage != null && File(backgroundImage!).existsSync();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final sheetL10n = AppLocalizations.of(ctx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _handle(theme),
              const SizedBox(height: 14),
              Text(sheetL10n.backgroundLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.add_photo_alternate_outlined),
                title: Text(hasImage ? sheetL10n.changeBackgroundImage : sheetL10n.chooseBackgroundImage),
                onTap: () async {
                  Navigator.pop(ctx);
                  final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                  if (picked != null) {
                    onBackgroundChanged(backgroundImage: picked.path);
                    HapticFeedback.lightImpact();
                  }
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(bgColors.length, (i) {
                  final hex = bgColors[i] != null ? colorToHex(bgColors[i]!) : null;
                  return GestureDetector(
                    onTap: () {
                      onBackgroundChanged(backgroundColor: hex ?? '', backgroundImage: '');
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: bgColors[i] ?? theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
                      ),
                      child: bgColors[i] == null ? const Icon(Icons.block, size: 18) : null,
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _handle(ThemeData theme) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _AaFormatSizeTab extends StatefulWidget {
  final double fontSize;
  final OnApplyInlineStyle onApply;

  const _AaFormatSizeTab({required this.fontSize, required this.onApply});

  @override
  State<_AaFormatSizeTab> createState() => _AaFormatSizeTabState();
}

class _AaFormatSizeTabState extends State<_AaFormatSizeTab> {
  late double _tempSize;

  @override
  void initState() {
    super.initState();
    _tempSize = widget.fontSize;
  }

  @override
  void didUpdateWidget(covariant _AaFormatSizeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fontSize != widget.fontSize) _tempSize = widget.fontSize;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => widget.onApply(fontSizeDelta: -2),
                icon: const Icon(Icons.text_decrease_rounded),
                style: IconButton.styleFrom(backgroundColor: theme.colorScheme.surfaceContainerHighest),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    l10n.fontSizeLabel(_tempSize),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => widget.onApply(fontSizeDelta: 2),
                icon: const Icon(Icons.text_increase_rounded),
                style: IconButton.styleFrom(backgroundColor: theme.colorScheme.surfaceContainerHighest),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final preset in [13.0, 16.0, 20.0, 24.0])
                ActionChip(
                  label: Text('${preset.round()}'),
                  onPressed: () {
                    setState(() => _tempSize = preset);
                    widget.onApply(fontSize: preset);
                  },
                ),
            ],
          ),
          Slider(
            value: _tempSize,
            min: 12,
            max: 28,
            divisions: 16,
            activeColor: AppTheme.primaryColor,
            onChanged: (v) => setState(() => _tempSize = v),
            onChangeEnd: (v) => widget.onApply(fontSize: v),
          ),
        ],
      ),
    );
  }
}
