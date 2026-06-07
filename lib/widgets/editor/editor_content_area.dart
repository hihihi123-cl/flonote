import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../models/paragraph_line_style.dart';
import '../../utils/editor_content_utils.dart';
import '../../utils/inline_style_codec.dart';
import '../../utils/app_fonts.dart';
import '../../utils/color_utils.dart';
import '../../utils/theme.dart';
import '../styled_text_controller.dart';

class EditorContentArea extends StatefulWidget {
  final StyledTextController contentController;
  final FocusNode contentFocusNode;
  final double fontSize;
  final String? fontFamily;
  final String? textColor;
  final bool showLineNumbers;

  const EditorContentArea({
    super.key,
    required this.contentController,
    required this.contentFocusNode,
    required this.fontSize,
    this.fontFamily,
    this.textColor,
    this.showLineNumbers = false,
  });

  @override
  State<EditorContentArea> createState() => _EditorContentAreaState();
}

class _EditorContentAreaState extends State<EditorContentArea> {
  final ScrollController _scrollController = ScrollController();
  String _lastVisualContentKey = '';

  @override
  void initState() {
    super.initState();
    _lastVisualContentKey = _visualContentKey();
    widget.contentController.addListener(_onContentChanged);
  }

  @override
  void didUpdateWidget(EditorContentArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentController != widget.contentController) {
      oldWidget.contentController.removeListener(_onContentChanged);
      widget.contentController.addListener(_onContentChanged);
      _lastVisualContentKey = _visualContentKey();
    } else if (oldWidget.fontSize != widget.fontSize ||
        oldWidget.fontFamily != widget.fontFamily ||
        oldWidget.textColor != widget.textColor) {
      _lastVisualContentKey = '';
      _onContentChanged();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.contentController.removeListener(_onContentChanged);
    super.dispose();
  }

  void _onContentChanged() {
    final key = _visualContentKey();
    if (key == _lastVisualContentKey) return;
    _lastVisualContentKey = key;
    if (mounted) setState(() {});
  }

  String _visualContentKey() {
    final controller = widget.contentController;
    return '${controller.text}|'
        '${InlineStyleCodec.spansFingerprint(controller.spans)}|'
        '${EditorContentUtils.paragraphFingerprint(controller.lineStyles)}|'
        '${widget.fontSize}|${widget.fontFamily}|${widget.textColor}';
  }

  int _lineCount(String text) {
    if (text.isEmpty) return 1;
    return '\n'.allMatches(text).length + 1;
  }

  double _lineGutterWidth(int lineCount) {
    final digits = lineCount.toString().length;
    return math.max(28.0, 10.0 + digits * 8.0);
  }

  String? _paraGutterLabel(ParagraphLineStyle? style) {
    if (style == null || style.isDefault) return null;
    final parts = <String>[];
    if (style.quote) parts.add('❝');
    if (style.align == 'c') {
      parts.add('≡');
    } else if (style.align == 'r') {
      parts.add('⟩');
    } else if (style.align == 'j') {
      parts.add('☰');
    }
    return parts.isEmpty ? null : parts.join();
  }

  Widget _buildLineGutter({
    required int lineCount,
    required double lineHeight,
    required double viewportHeight,
    required double scrollOffset,
    required Color color,
    required Map<int, ParagraphLineStyle> lineStyles,
    required bool showNumbers,
  }) {
    final gutterWidth = showNumbers ? _lineGutterWidth(lineCount) + 14 : 18.0;
    final firstLine = (scrollOffset / lineHeight).floor().clamp(0, lineCount - 1);
    final visibleLines = (viewportHeight / lineHeight).ceil() + 2;
    final lastLine = math.min(lineCount, firstLine + visibleLines);

    return SizedBox(
      width: gutterWidth,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            for (int i = firstLine; i < lastLine; i++) ...[
              if (_paraGutterLabel(lineStyles[i]) != null)
                Positioned(
                  top: i * lineHeight - scrollOffset + 2,
                  left: 0,
                  width: 14,
                  height: lineHeight,
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      _paraGutterLabel(lineStyles[i])!,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(fontSize: 9, height: 1, color: color.withValues(alpha: 0.85)),
                    ),
                  ),
                ),
              if (showNumbers)
                Positioned(
                  top: i * lineHeight - scrollOffset + 2,
                  left: 14,
                  right: 0,
                  height: lineHeight,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Text(
                        '${i + 1}',
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1,
                          color: color,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final parsedColor = parseHexColor(widget.textColor);
    final textColorResolved = parsedColor ?? theme.colorScheme.onSurface;
    final hintColor = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45);
    const bodyLineHeight = 1.7;
    final controller = widget.contentController;
    final maxBodyFontSize = controller.maxFontSizeFor(baseFontSize: widget.fontSize);
    final bodyStyle = AppFonts.applyToStyle(
      widget.fontFamily?.isNotEmpty == true ? widget.fontFamily : null,
      TextStyle(
        fontSize: widget.fontSize,
        height: bodyLineHeight,
        color: textColorResolved,
      ),
    );
    final bodyStrut = StrutStyle(
      fontSize: maxBodyFontSize,
      height: bodyLineHeight,
      fontFamily: bodyStyle.fontFamily,
      leadingDistribution: TextLeadingDistribution.even,
      forceStrutHeight: true,
    );
    final lineHeightPx = maxBodyFontSize * bodyLineHeight;
    final lineCount = _lineCount(controller.text);
    final lineStyles = controller.lineStyles;
    final hasParaStyles = lineStyles.values.any((s) => !s.isDefault);
    final showGutter = widget.showLineNumbers || hasParaStyles;
    final lineNumColor = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
        boxShadow: AppTheme.softShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showGutter) ...[
                  AnimatedBuilder(
                    animation: _scrollController,
                    builder: (context, _) {
                      final scrollOffset =
                          _scrollController.hasClients ? _scrollController.offset : 0.0;
                      return _buildLineGutter(
                        lineCount: lineCount,
                        lineHeight: lineHeightPx,
                        viewportHeight: constraints.maxHeight,
                        scrollOffset: scrollOffset,
                        color: lineNumColor,
                        lineStyles: lineStyles,
                        showNumbers: widget.showLineNumbers,
                      );
                    },
                  ),
                  Container(
                    width: 1,
                    margin: const EdgeInsets.only(right: 8, top: 2, bottom: 2),
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                ],
                Expanded(
                  child: RepaintBoundary(
                    child: TextField(
                      controller: controller,
                      focusNode: widget.contentFocusNode,
                      scrollController: _scrollController,
                      expands: true,
                      maxLines: null,
                      minLines: null,
                      keyboardType: TextInputType.multiline,
                      textAlignVertical: TextAlignVertical.top,
                      scrollPhysics: const ClampingScrollPhysics(),
                      scrollPadding: const EdgeInsets.only(bottom: 180),
                      strutStyle: bodyStrut,
                      decoration: InputDecoration(
                        hintText: l10n.writeHint,
                        hintStyle: TextStyle(
                          color: hintColor,
                          fontSize: widget.fontSize,
                          height: bodyLineHeight,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.only(top: 2),
                        alignLabelWithHint: true,
                      ),
                      style: bodyStyle,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
