import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/editor_media_item.dart';
import '../models/copied_text_format.dart';
import '../models/inline_text_style.dart';
import '../models/paragraph_line_style.dart';
import '../utils/color_utils.dart';
import '../utils/app_fonts.dart';
import '../utils/inline_style_codec.dart';
import '../utils/rich_text_parser.dart';

class StyledTextController extends TextEditingController {
  StyledTextController({
    super.text,
    List<InlineStyleSpan>? spans,
    Map<int, ParagraphLineStyle>? lineStyles,
  })  : spans = List.of(spans ?? []),
        lineStyles = Map.of(lineStyles ?? {}) {
    _previousValue = value;
  }

  List<InlineStyleSpan> spans;
  Map<int, ParagraphLineStyle> lineStyles;
  List<EditorMediaItem> inlineMedia = [];
  CopiedTextFormat? _copiedFormat;
  TextSelection? _savedSelection;
  TextEditingValue? _previousValue;
  bool _internalValueUpdate = false;

  factory StyledTextController.fromMarked(String marked) {
    final decoded = InlineStyleCodec.decode(marked);
    return StyledTextController(text: decoded.plain, spans: decoded.spans);
  }

  String toMarked() => InlineStyleCodec.encode(text, spans);

  void rememberSelection() {
    final sel = selection;
    if (sel.isValid) {
      _savedSelection = sel;
    }
  }

  void clearSavedSelection() => _savedSelection = null;

  void _restoreSelectionIfNeeded() {
    if (_savedSelection == null || !_savedSelection!.isValid) return;
    _internalValueUpdate = true;
    value = value.copyWith(selection: _savedSelection!);
    _internalValueUpdate = false;
  }

  TextSelection _effectiveSelection() {
    final sel = selection;
    if (sel.isValid) return sel;
    if (_savedSelection != null && _savedSelection!.isValid) return _savedSelection!;
    return const TextSelection.collapsed(offset: 0);
  }

  void _refreshParagraphStyles() {
    notifyListeners();
  }

  bool get hasSelection {
    final sel = selection;
    return sel.isValid && sel.start >= 0 && sel.end > sel.start;
  }

  @override
  set value(TextEditingValue newValue) {
    if (_internalValueUpdate) {
      _previousValue = newValue;
      super.value = newValue;
      return;
    }

    var neu = newValue;
    if (_previousValue != null && _previousValue!.text != neu.text) {
      neu = _coerceMediaMarkerEdits(_previousValue!, neu);
      _adjustSpansForEdit(_previousValue!, neu);
      _adjustLineStylesForEdit(_previousValue!, neu);
    }
    _previousValue = neu;
    super.value = neu;
  }

  void _adjustSpansForEdit(TextEditingValue old, TextEditingValue neu) {
    final oldText = old.text;
    final newText = neu.text;

    var prefix = 0;
    final minLen = oldText.length < newText.length ? oldText.length : newText.length;
    while (prefix < minLen && oldText[prefix] == newText[prefix]) {
      prefix++;
    }

    var oldSuffix = oldText.length;
    var newSuffix = newText.length;
    while (oldSuffix > prefix &&
        newSuffix > prefix &&
        oldText[oldSuffix - 1] == newText[newSuffix - 1]) {
      oldSuffix--;
      newSuffix--;
    }

    final changeStart = prefix;
    final changeEnd = oldSuffix;
    final insertedLen = newSuffix - prefix;
    final removedLen = changeEnd - changeStart;
    final isNewlineInsert = insertedLen > 0 &&
        removedLen == 0 &&
        prefix < newText.length &&
        newText.substring(prefix, prefix + insertedLen).contains('\n');

    if (removedLen > 0) {
      spans = _adjustSpansForDeletion(spans, changeStart, changeEnd);
    }
    if (insertedLen > 0) {
      spans = _adjustSpansForInsertion(spans, changeStart, insertedLen);
      if (isNewlineInsert) {
        _stripSpanStylesAfterNewline(changeStart);
      }
    }
  }

  List<InlineStyleSpan> _adjustSpansForDeletion(
    List<InlineStyleSpan> input,
    int changeStart,
    int changeEnd,
  ) {
    final removedLen = changeEnd - changeStart;
    final updated = <InlineStyleSpan>[];

    for (final span in input) {
      var start = span.start;
      var end = span.end;

      if (end <= changeStart) {
        // Entirely before deleted region.
      } else if (start >= changeEnd) {
        start -= removedLen;
        end -= removedLen;
      } else {
        start = start < changeStart ? start : changeStart;
        final overlapStart = start > changeStart ? start : changeStart;
        final overlapEnd = end < changeEnd ? end : changeEnd;
        final overlapLen = overlapEnd > overlapStart ? overlapEnd - overlapStart : 0;
        end -= overlapLen;
      }

      if (start < end) {
        updated.add(span.copyWith(start: start, end: end));
      }
    }
    return updated;
  }

  List<InlineStyleSpan> _adjustSpansForInsertion(
    List<InlineStyleSpan> input,
    int changeStart,
    int insertedLen,
  ) {
    final extendEndOnly = input.any((span) => span.end == changeStart);
    final updated = <InlineStyleSpan>[];

    for (final span in input) {
      var start = span.start;
      var end = span.end;

      if (end < changeStart) {
        // Entirely before insertion point.
      } else if (start > changeStart) {
        start += insertedLen;
        end += insertedLen;
      } else if (span.end == changeStart ||
          (!extendEndOnly && start <= changeStart && changeStart < end)) {
        end += insertedLen;
      } else if (start == changeStart) {
        start += insertedLen;
        end += insertedLen;
      } else {
        end += insertedLen;
      }

      if (start < end) {
        updated.add(span.copyWith(start: start, end: end));
      }
    }
    return updated;
  }

  void _stripSpanStylesAfterNewline(int newlineIndex) {
    final updated = <InlineStyleSpan>[];
    for (final span in spans) {
      if (span.end <= newlineIndex) {
        updated.add(span);
        continue;
      }
      if (span.start < newlineIndex) {
        updated.add(span.copyWith(end: newlineIndex));
      }
    }
    spans = updated;
  }

  void _adjustLineStylesForEdit(TextEditingValue old, TextEditingValue neu) {
    final oldLines = old.text.isEmpty ? 1 : '\n'.allMatches(old.text).length + 1;
    final newLines = neu.text.isEmpty ? 1 : '\n'.allMatches(neu.text).length + 1;
    final lineDelta = newLines - oldLines;

    var prefix = 0;
    final minLen = old.text.length < neu.text.length ? old.text.length : neu.text.length;
    while (prefix < minLen && old.text[prefix] == neu.text[prefix]) {
      prefix++;
    }

    if (lineDelta == 0) {
      return;
    }

    final insertLine = _lineIndexAtIn(old.text, prefix);

    if (lineDelta > 0) {
      final lineStart = _lineStart(old.text, insertLine);
      final atLineStart = prefix <= lineStart;
      final updated = <int, ParagraphLineStyle>{};

      for (final entry in lineStyles.entries) {
        final idx = entry.key;
        final style = entry.value;
        if (idx < insertLine) {
          updated[idx] = style;
        } else if (idx > insertLine) {
          updated[idx + lineDelta] = style;
        } else if (atLineStart) {
          updated[insertLine + 1] = style;
        } else {
          updated[insertLine] = style;
        }
      }
      lineStyles = updated;
      return;
    }

    final mergedLine = _lineIndexAtIn(neu.text, prefix);
    final updated = <int, ParagraphLineStyle>{};
    for (final entry in lineStyles.entries) {
      final idx = entry.key;
      final style = entry.value;
      if (idx < mergedLine) {
        updated[idx] = style;
      } else if (idx == mergedLine + 1) {
        continue;
      } else if (idx > mergedLine + 1) {
        updated[idx + lineDelta] = style;
      } else if (idx == mergedLine && !updated.containsKey(mergedLine)) {
        updated[mergedLine] = style;
      }
    }
    lineStyles = updated;
  }

  int _lineIndexAtIn(String source, int offset) {
    if (source.isEmpty || offset <= 0) return 0;
    final safe = offset.clamp(0, source.length);
    return '\n'.allMatches(source.substring(0, safe)).length;
  }

  int _lineStart(String source, int lineIndex) {
    if (lineIndex <= 0) return 0;
    var count = 0;
    for (var i = 0; i < source.length; i++) {
      if (source[i] == '\n') {
        count++;
        if (count == lineIndex) return i + 1;
      }
    }
    return 0;
  }

  int _lineIndexAt(int offset) {
    return _lineIndexAtIn(text, offset);
  }

  List<int> _selectedLineIndices() {
    final sel = _effectiveSelection();
    final startLine = _lineIndexAt(sel.start);
    var endOffset = sel.end;
    if (endOffset > sel.start && endOffset <= text.length && text[endOffset - 1] == '\n') {
      endOffset--;
    }
    final endLine = _lineIndexAt(endOffset);
    return [for (var i = startLine; i <= endLine; i++) i];
  }

  bool toggleQuoteOnLines() {
    _restoreSelectionIfNeeded();
    final lines = _selectedLineIndices();
    if (lines.isEmpty) return false;
    final allQuoted = lines.every((i) => lineStyles[i]?.quote == true);
    for (final i in lines) {
      final cur = lineStyles[i] ?? const ParagraphLineStyle();
      if (allQuoted) {
        final next = cur.copyWith(quote: false);
        if (next.isDefault) {
          lineStyles.remove(i);
        } else {
          lineStyles[i] = next;
        }
      } else {
        lineStyles[i] = cur.copyWith(quote: true);
      }
    }
    _refreshParagraphStyles();
    return true;
  }

  bool setAlignOnLines(String align) {
    _restoreSelectionIfNeeded();
    final lines = _selectedLineIndices();
    if (lines.isEmpty) return false;
    for (final i in lines) {
      final cur = lineStyles[i] ?? const ParagraphLineStyle();
      final next = cur.copyWith(align: align);
      if (next.isDefault) {
        lineStyles.remove(i);
      } else {
        lineStyles[i] = next;
      }
    }
    _refreshParagraphStyles();
    return true;
  }

  InlineStyleSpan? _mergedSpanAt(int index) {
    String? color;
    double? fontSize;
    String? fontFamily;
    bool? bold;
    bool? italic;
    bool? underline;
    bool? strikethrough;
    String? highlightColor;
    for (final span in spans) {
      if (index >= span.start && index < span.end) {
        color ??= span.color;
        fontSize ??= span.fontSize;
        fontFamily ??= span.fontFamily;
        bold ??= span.bold;
        italic ??= span.italic;
        underline ??= span.underline;
        strikethrough ??= span.strikethrough;
        highlightColor ??= span.highlightColor;
      }
    }
    if (color == null &&
        fontSize == null &&
        fontFamily == null &&
        bold != true &&
        italic != true &&
        underline != true &&
        strikethrough != true &&
        highlightColor == null) {
      return null;
    }
    return InlineStyleSpan(
      start: index,
      end: index + 1,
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

  void _applyStyleToSelection(InlineStyleSpan patch) {
    final sel = selection;
    if (!sel.isValid || sel.start >= sel.end) return;

    final start = sel.start;
    final end = sel.end;
    final next = <InlineStyleSpan>[];

    for (final span in spans) {
      if (span.end <= start || span.start >= end) {
        next.add(span);
        continue;
      }
      if (span.start < start) next.add(span.copyWith(end: start));
      if (span.end > end) next.add(span.copyWith(start: end));
    }

    final mid = (start + end) ~/ 2;
    final existing = _mergedSpanAt(mid);

    next.add(InlineStyleSpan(
      start: start,
      end: end,
      color: patch.color ?? existing?.color,
      fontSize: patch.fontSize ?? existing?.fontSize,
      fontFamily: patch.fontFamily ?? existing?.fontFamily,
      bold: patch.bold ?? existing?.bold,
      italic: patch.italic ?? existing?.italic,
      underline: patch.underline ?? existing?.underline,
      strikethrough: patch.strikethrough ?? existing?.strikethrough,
      highlightColor: patch.highlightColor ?? existing?.highlightColor,
    ));

    spans = next..sort((a, b) => a.start.compareTo(b.start));
    notifyListeners();
  }

  void _stripStyleInSelection({
    bool clearColor = false,
    bool clearFontSize = false,
    bool clearFontFamily = false,
    bool clearBold = false,
    bool clearItalic = false,
    bool clearUnderline = false,
    bool clearStrikethrough = false,
    bool clearHighlight = false,
  }) {
    final sel = selection;
    if (!sel.isValid || sel.start >= sel.end) return;

    final start = sel.start;
    final end = sel.end;
    final next = <InlineStyleSpan>[];

    for (final span in spans) {
      if (span.end <= start || span.start >= end) {
        next.add(span);
        continue;
      }
      if (span.start < start) next.add(span.copyWith(end: start));
      if (span.end > end) next.add(span.copyWith(start: end));

      final overlapStart = span.start < start ? start : span.start;
      final overlapEnd = span.end > end ? end : span.end;
      if (overlapStart < overlapEnd) {
        next.add(span.copyWith(
          start: overlapStart,
          end: overlapEnd,
          clearColor: clearColor,
          clearFontSize: clearFontSize,
          clearFontFamily: clearFontFamily,
          clearBold: clearBold,
          clearItalic: clearItalic,
          clearUnderline: clearUnderline,
          clearStrikethrough: clearStrikethrough,
          clearHighlight: clearHighlight,
        ));
      }
    }

    spans = next.where((s) => !s.isEmpty && s.start < s.end).toList();
    notifyListeners();
  }

  bool applyColor(String hex) {
    _restoreSelectionIfNeeded();
    if (!hasSelection) return false;
    if (hex.isEmpty) {
      _stripStyleInSelection(clearColor: true);
    } else {
      final normalized = hex.startsWith('#') ? hex : '#$hex';
      _applyStyleToSelection(InlineStyleSpan(start: 0, end: 0, color: normalized));
    }
    return true;
  }

  bool applySize(double size) {
    _restoreSelectionIfNeeded();
    if (!hasSelection) return false;
    _applyStyleToSelection(InlineStyleSpan(start: 0, end: 0, fontSize: size));
    return true;
  }

  bool adjustFontSizeDelta(double delta, {required double baseFontSize}) {
    _restoreSelectionIfNeeded();
    if (!hasSelection) return false;
    final mid = (selection.start + selection.end) ~/ 2;
    final existing = _mergedSpanAt(mid);
    final current = existing?.fontSize ?? baseFontSize;
    final next = (current + delta).clamp(12.0, 32.0);
    _applyStyleToSelection(InlineStyleSpan(start: 0, end: 0, fontSize: next));
    return true;
  }

  bool applyFont(String fontName) {
    _restoreSelectionIfNeeded();
    if (!hasSelection) return false;
    final normalized = _normalizeFontName(fontName);
    if (normalized == 'System') {
      _stripStyleInSelection(clearFontFamily: true);
    } else {
      _applyStyleToSelection(InlineStyleSpan(start: 0, end: 0, fontFamily: normalized));
    }
    return true;
  }

  bool toggleBold() => _toggleBool((v) => InlineStyleSpan(start: 0, end: 0, bold: v), (s) => s?.bold == true, clearBold: true);
  bool toggleItalic() => _toggleBool((v) => InlineStyleSpan(start: 0, end: 0, italic: v), (s) => s?.italic == true, clearItalic: true);
  bool toggleUnderline() => _toggleBool((v) => InlineStyleSpan(start: 0, end: 0, underline: v), (s) => s?.underline == true, clearUnderline: true);
  bool toggleStrikethrough() => _toggleBool((v) => InlineStyleSpan(start: 0, end: 0, strikethrough: v), (s) => s?.strikethrough == true, clearStrikethrough: true);

  bool _toggleBool(
    InlineStyleSpan Function(bool value) patch,
    bool Function(InlineStyleSpan? s) isOn, {
    bool clearBold = false,
    bool clearItalic = false,
    bool clearUnderline = false,
    bool clearStrikethrough = false,
  }) {
    _restoreSelectionIfNeeded();
    if (!hasSelection) return false;
    final mid = (selection.start + selection.end) ~/ 2;
    final existing = _mergedSpanAt(mid);
    if (isOn(existing)) {
      _stripStyleInSelection(
        clearBold: clearBold,
        clearItalic: clearItalic,
        clearUnderline: clearUnderline,
        clearStrikethrough: clearStrikethrough,
      );
    } else {
      _applyStyleToSelection(patch(true));
    }
    return true;
  }

  bool applyHighlight(String hex) {
    _restoreSelectionIfNeeded();
    if (!hasSelection) return false;
    if (hex.isEmpty) {
      _stripStyleInSelection(clearHighlight: true);
    } else {
      final normalized = hex.startsWith('#') ? hex : '#$hex';
      _applyStyleToSelection(InlineStyleSpan(start: 0, end: 0, highlightColor: normalized));
    }
    return true;
  }

  static const imgMarker = '[img]';
  static const audMarker = '[aud]';
  static final _blockMarkerRe = RegExp(r'\[(img|aud)\]|\[todo:[^\]]+\]');
  static final _imgAudMarkerRe = RegExp(r'\[(img|aud)\]');
  static final _markerOnlyLineRe = RegExp(r'^\s*(\[(img|aud)\]|\[todo:[^\]]+\])\s*$');
  static final _invalidBlockFragmentRe = RegExp(
    r'\[(?:img|aud|todo:|tod|to|im|i|au|ud|mg)[^\]]{0,64}\]?',
  );

  static bool isBlockMarker(String marker) {
    return marker == imgMarker || marker == audMarker || marker.startsWith('[todo:');
  }

  TextEditingValue _coerceMediaMarkerEdits(TextEditingValue old, TextEditingValue neu) {
    var result = _fixEnterInsideBlockMarker(old, neu);
    result = _removeTouchedBlockMarkers(old, result);
    final cleaned = _stripInvalidBlockFragments(result.text);
    if (cleaned == result.text) return result;
    return _adjustValueAfterTextCleanup(result, cleaned);
  }

  TextEditingValue _adjustValueAfterTextCleanup(TextEditingValue value, String cleaned) {
    var cursor = value.selection.baseOffset;
    final oldText = value.text;
    if (cursor > cleaned.length) cursor = cleaned.length;

    var searchFrom = 0;
    while (searchFrom < oldText.length && searchFrom < cleaned.length) {
      if (oldText[searchFrom] != cleaned[searchFrom]) break;
      searchFrom++;
    }

    var oldIdx = oldText.length;
    var newIdx = cleaned.length;
    while (oldIdx > searchFrom && newIdx > searchFrom && oldText[oldIdx - 1] == cleaned[newIdx - 1]) {
      oldIdx--;
      newIdx--;
    }

    final removedLen = oldIdx - searchFrom;
    if (removedLen > 0) {
      if (cursor >= oldIdx) {
        cursor -= removedLen;
      } else if (cursor > searchFrom) {
        cursor = searchFrom;
      }
    }

    return value.copyWith(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cursor.clamp(0, cleaned.length)),
    );
  }

  TextEditingValue _fixEnterInsideBlockMarker(TextEditingValue old, TextEditingValue neu) {
    if (neu.text.length != old.text.length + 1) return neu;

    final range = _changeRange(old.text, neu.text);
    if (range.inserted != '\n') return neu;

    final cursor = old.selection.isValid ? old.selection.start : range.start;
    for (final m in _blockMarkerRe.allMatches(old.text)) {
      if (cursor > m.start && cursor < m.end) {
        var insertAt = m.end;
        if (insertAt < old.text.length && old.text[insertAt] == '\n') insertAt++;
        final text = '${old.text.substring(0, insertAt)}\n${old.text.substring(insertAt)}';
        return TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: insertAt + 1),
        );
      }
    }
    return neu;
  }

  TextEditingValue _removeTouchedBlockMarkers(TextEditingValue old, TextEditingValue neu) {
    final range = _changeRange(old.text, neu.text);
    final toRemove = <int>[];
    for (final m in _blockMarkerRe.allMatches(old.text)) {
      if (m.start < range.oldEnd && m.end > range.start) {
        toRemove.add(m.start);
      }
    }
    if (toRemove.isEmpty) return neu;

    var text = neu.text;
    var cursor = neu.selection.isValid ? neu.selection.baseOffset : range.start;

    for (final start in toRemove.toList()..sort((a, b) => b.compareTo(a))) {
      final before = text;
      var removed = _deleteMarkerBlock(text, start);
      removed ??= _collapseMarkerLineFallback(text, start, old.text);
      if (removed == null) continue;

      final removeStart = removed.removeStart;
      final deletedLen = before.length - removed.text.length;
      text = removed.text;

      if (cursor >= removeStart + deletedLen) {
        cursor -= deletedLen;
      } else if (cursor > removeStart) {
        cursor = removeStart;
      }
    }

    return neu.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: cursor.clamp(0, text.length)),
    );
  }

  String _stripInvalidBlockFragments(String text) {
    if (text.isEmpty) return text;
    var result = text;
    for (final m in _invalidBlockFragmentRe.allMatches(text).toList().reversed) {
      final token = m.group(0)!;
      if (_blockMarkerRe.hasMatch(token)) continue;
      result = result.substring(0, m.start) + result.substring(m.end);
    }
    return result;
  }

  ({int start, int oldEnd, String inserted}) _changeRange(String oldText, String newText) {
    var prefix = 0;
    final minLen = oldText.length < newText.length ? oldText.length : newText.length;
    while (prefix < minLen && oldText[prefix] == newText[prefix]) {
      prefix++;
    }

    var oldSuffix = oldText.length;
    var newSuffix = newText.length;
    while (oldSuffix > prefix &&
        newSuffix > prefix &&
        oldText[oldSuffix - 1] == newText[newSuffix - 1]) {
      oldSuffix--;
      newSuffix--;
    }

    final inserted = newSuffix > prefix ? newText.substring(prefix, newSuffix) : '';
    return (start: prefix, oldEnd: oldSuffix, inserted: inserted);
  }

  ({String text, int removeStart})? _deleteMarkerBlock(String text, int markerStart) {
    for (final m in _blockMarkerRe.allMatches(text)) {
      if (m.start != markerStart) continue;

      var removeStart = m.start;
      var removeEnd = m.end;
      final lineStart = removeStart == 0 ? 0 : text.lastIndexOf('\n', removeStart - 1) + 1;
      final nextNl = text.indexOf('\n', removeEnd);
      final lineEnd = nextNl < 0 ? text.length : nextNl;
      final line = text.substring(lineStart, lineEnd);

      if (_markerOnlyLineRe.hasMatch(line)) {
        removeStart = lineStart;
        removeEnd = nextNl < 0 ? text.length : nextNl + 1;
      } else {
        if (removeStart > 0 && text[removeStart - 1] == '\n') removeStart--;
        if (removeEnd < text.length && text[removeEnd] == '\n') removeEnd++;
      }

      return (
        text: text.substring(0, removeStart) + text.substring(removeEnd),
        removeStart: removeStart,
      );
    }
    return null;
  }

  ({String text, int removeStart})? _collapseMarkerLineFallback(
    String text,
    int markerStart,
    String oldText,
  ) {
    final markerLineStart = markerStart == 0 ? 0 : oldText.lastIndexOf('\n', markerStart - 1) + 1;
    final oldNextNl = oldText.indexOf('\n', markerLineStart);
    final oldLineEnd = oldNextNl < 0 ? oldText.length : oldNextNl;
    final oldLine = oldText.substring(markerLineStart, oldLineEnd);

    if (!_markerOnlyLineRe.hasMatch(oldLine)) {
      return _deleteMarkerBlock(text, markerStart);
    }

    final lineStart = _alignedOffset(oldText, text, markerLineStart);
    if (lineStart == null || lineStart > text.length) return null;

    final nextNl = text.indexOf('\n', lineStart);
    final removeEnd = nextNl < 0 ? text.length : nextNl + 1;

    return (
      text: text.substring(0, lineStart) + text.substring(removeEnd),
      removeStart: lineStart,
    );
  }

  int? _alignedOffset(String oldText, String newText, int oldOffset) {
    if (oldOffset <= oldText.length &&
        oldOffset <= newText.length &&
        oldText.substring(0, oldOffset) == newText.substring(0, oldOffset)) {
      return oldOffset;
    }
    return null;
  }

  ({String text, int removeStart})? _deleteMediaBlockByIndex(String text, int mediaIndex) {
    var count = 0;
    for (final m in _imgAudMarkerRe.allMatches(text)) {
      if (count == mediaIndex) return _deleteMarkerBlock(text, m.start);
      count++;
    }
    return null;
  }

  void setInlineMedia(List<EditorMediaItem> items) {
    inlineMedia = List.of(items);
    notifyListeners();
  }

  void insertTodoMarker(String todoText) {
    insertMediaMarker('[todo:$todoText]');
  }

  void insertMediaMarker(String marker) {
    _restoreSelectionIfNeeded();
    final sel = selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : start;

    var insert = marker;
    if (isBlockMarker(marker)) {
      final padBefore = start > 0 && text[start - 1] != '\n' ? '\n' : '';
      insert = '$padBefore$marker\n';
    } else if (start == end) {
      final padBefore = start > 0 && text[start - 1] != '\n' ? '\n' : '';
      final padAfter = start < text.length && text[start] != '\n' ? '\n' : '';
      insert = '$padBefore$marker$padAfter';
    }

    final newText = text.replaceRange(start, end, insert);
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + insert.length),
    );
  }

  bool removeNthMediaMarker(String marker, int index) {
    if (marker != imgMarker && marker != audMarker) return false;
    final removed = _deleteMediaBlockByIndex(text, index);
    if (removed == null) return false;
    value = TextEditingValue(
      text: removed.text,
      selection: TextSelection.collapsed(offset: removed.removeStart),
    );
    return true;
  }

  bool clearFormatting() {
    _restoreSelectionIfNeeded();
    if (!hasSelection) return false;
    final start = selection.start;
    final end = selection.end;
    spans = spans.where((s) => s.end <= start || s.start >= end).toList();
    notifyListeners();
    return true;
  }

  bool get hasCopiedFormat => _copiedFormat != null;

  void clearCopiedFormat() => _copiedFormat = null;

  bool captureFormatFromSelection() {
    _restoreSelectionIfNeeded();
    final sel = selection;
    if (!sel.isValid || text.isEmpty) return false;

    final int sampleIndex;
    final List<int> lines;
    if (hasSelection) {
      sampleIndex = (sel.start + sel.end) ~/ 2;
      lines = _selectedLineIndices();
    } else {
      sampleIndex = sel.baseOffset > 0 ? sel.baseOffset - 1 : 0;
      lines = [_lineIndexAt(sampleIndex.clamp(0, text.length - 1))];
    }

    final merged = _mergedSpanAt(sampleIndex);
    final para = lines.isEmpty
        ? const ParagraphLineStyle()
        : (lineStyles[lines.first] ?? const ParagraphLineStyle());

    _copiedFormat = CopiedTextFormat(
      color: merged?.color,
      fontSize: merged?.fontSize,
      fontFamily: merged?.fontFamily,
      bold: merged?.bold == true,
      italic: merged?.italic == true,
      underline: merged?.underline == true,
      strikethrough: merged?.strikethrough == true,
      highlightColor: merged?.highlightColor,
      paragraph: para,
    );
    return true;
  }

  bool applyCopiedFormatToSelection() {
    if (_copiedFormat == null) return false;
    if (!hasSelection) {
      _restoreSelectionIfNeeded();
    }
    if (!hasSelection) return false;
    clearSavedSelection();

    clearFormatting();

    final format = _copiedFormat!;
    if (format.hasInlineStyle) {
      _applyStyleToSelection(InlineStyleSpan(
        start: 0,
        end: 0,
        color: format.color,
        fontSize: format.fontSize,
        fontFamily: format.fontFamily,
        bold: format.bold ? true : null,
        italic: format.italic ? true : null,
        underline: format.underline ? true : null,
        strikethrough: format.strikethrough ? true : null,
        highlightColor: format.highlightColor,
      ));
    }

    for (final line in _selectedLineIndices()) {
      if (format.paragraph.isDefault) {
        lineStyles.remove(line);
      } else {
        lineStyles[line] = format.paragraph;
      }
    }
    _refreshParagraphStyles();
    return true;
  }

  static String _normalizeFontName(String fontName) => AppFonts.normalize(fontName);

  double maxFontSizeFor({required double baseFontSize}) {
    var max = baseFontSize;
    for (final span in spans) {
      if (span.fontSize != null && span.fontSize! > max) {
        max = span.fontSize!;
      }
    }
    return max;
  }

  TextStyle _styleAt(int index, TextStyle base) {
    final lineHeight = base.height ?? 1.7;
    var style = base.copyWith(height: lineHeight);

    final para = lineStyles[_lineIndexAt(index)];
    if (para?.quote == true) {
      style = style.copyWith(
        fontStyle: FontStyle.italic,
        color: (style.color ?? base.color)?.withValues(alpha: 0.82),
        backgroundColor: const Color(0xFFB0BEC5).withValues(alpha: 0.22),
      );
    }

    final merged = _mergedSpanAt(index);
    if (merged == null) return style;

    if (merged.color != null) {
      final c = parseHexColor(merged.color);
      if (c != null) style = style.copyWith(color: c);
    }
    if (merged.fontSize != null) style = style.copyWith(fontSize: merged.fontSize);
    if (merged.fontFamily != null && merged.fontFamily != 'System') {
      style = AppFonts.applyToStyle(merged.fontFamily, style);
    }
    if (merged.bold == true) style = style.copyWith(fontWeight: FontWeight.w700);
    if (merged.italic == true) style = style.copyWith(fontStyle: FontStyle.italic);
    if (merged.highlightColor != null) {
      final bg = parseHexColor(merged.highlightColor);
      if (bg != null) style = style.copyWith(backgroundColor: bg);
    }

    final decorations = <TextDecoration>[];
    if (merged.underline == true) decorations.add(TextDecoration.underline);
    if (merged.strikethrough == true) decorations.add(TextDecoration.lineThrough);
    if (decorations.isNotEmpty) {
      style = style.copyWith(
        decoration: TextDecoration.combine(decorations),
        decorationColor: style.color,
      );
    }

    return style.copyWith(height: lineHeight);
  }

  List<InlineSpan> _styledRuns(String slice, int baseOffset, TextStyle base) {
    if (slice.isEmpty) return [];
    final runs = <InlineSpan>[];
    var runStart = 0;
    var runStyle = _styleAt(baseOffset, base);

    for (var i = 1; i <= slice.length; i++) {
      final nextStyle = i < slice.length ? _styleAt(baseOffset + i, base) : null;
      final changed = i == slice.length || !_stylesEqual(runStyle, nextStyle!);
      if (changed) {
        runs.add(TextSpan(text: slice.substring(runStart, i), style: runStyle));
        if (i < slice.length) {
          runStart = i;
          runStyle = nextStyle!;
        }
      }
    }
    return runs;
  }

  List<InlineSpan> _displaySpans(BuildContext context, TextStyle base) {
    if (!_blockMarkerRe.hasMatch(text)) {
      return _styledRuns(text, 0, base);
    }

    final l10n = AppLocalizations.of(context);
    final children = <InlineSpan>[];
    var last = 0;

    for (final match in _blockMarkerRe.allMatches(text)) {
      if (match.start > last) {
        children.addAll(_styledRuns(text.substring(last, match.start), last, base));
      }
      children.addAll(
        RichTextParser.parse(
          match.group(0)!,
          _styleAt(match.start, base),
          imageLabel: l10n.chipImage,
          audioLabel: l10n.chipAudio,
          taskLabel: l10n.chipTask,
        ),
      );
      last = match.end;
    }

    if (last < text.length) {
      children.addAll(_styledRuns(text.substring(last), last, base));
    }

    return children;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final lineHeight = base.height ?? 1.7;
    final rootStyle = base.copyWith(height: lineHeight);

    if (text.isEmpty) {
      return TextSpan(text: '', style: rootStyle);
    }

    return TextSpan(style: rootStyle, children: _displaySpans(context, base));
  }

  bool _stylesEqual(TextStyle a, TextStyle b) {
    return a.color == b.color &&
        a.fontSize == b.fontSize &&
        a.fontFamily == b.fontFamily &&
        a.fontWeight == b.fontWeight &&
        a.fontStyle == b.fontStyle &&
        a.backgroundColor == b.backgroundColor &&
        a.decoration == b.decoration;
  }
}
