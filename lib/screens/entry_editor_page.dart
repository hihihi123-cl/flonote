import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:record/record.dart';
import '../providers/journal_provider.dart';
import '../models/journal_entry.dart';
import '../models/editor_media_item.dart';
import '../utils/theme.dart';
import '../utils/editor_content_utils.dart';
import '../l10n/app_localizations.dart';
import '../widgets/editor/editor_emoji_panel.dart';
import '../widgets/editor/editor_content_area.dart';
import '../widgets/editor/editor_format_toolbar.dart';
import '../widgets/editor/editor_selection_hint.dart';
import '../widgets/editor/editor_recording_banner.dart';
import '../widgets/editor/editor_format_brush_banner.dart';
import '../widgets/editor/keyboard_bottom_inset.dart';
import '../utils/inline_style_codec.dart';
import '../widgets/styled_text_controller.dart';
import 'entry_detail_page.dart';

class EntryEditorPage extends StatefulWidget {
  final JournalEntry? entry;
  final DateTime? initialDate;
  /// When true (opened from detail), save/cancel returns via [Navigator.pop].
  final bool popOnSave;

  const EntryEditorPage({
    super.key,
    this.entry,
    this.initialDate,
    this.popOnSave = false,
  });

  @override
  State<EntryEditorPage> createState() => _EntryEditorPageState();
}

class _EntryEditorPageState extends State<EntryEditorPage> {
  late StyledTextController _contentController;
  late FocusNode _contentFocusNode;
  String? _fontFamily;
  double _fontSize = 16;
  String? _textColor;
  String? _backgroundColor;
  String? _backgroundImage;
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  Timer? _recordingTimer;
  final List<EditorMediaItem> _inlineMedia = [];
  String _prevText = '';
  bool _hasChanges = false;
  late String _initialSnapshot;
  int _charCount = 0;
  bool _hasSelection = false;
  bool _showLineNumbers = false;
  bool _showSelectionHint = false;
  bool _formatBrushActive = false;
  bool _formatBrushSticky = false;
  bool _formatBrushCanApply = false;
  TextSelection? _formatBrushCapturedRange;
  DateTime? _lastFormatBrushTap;
  Timer? _formatBrushCanApplyTimer;
  Timer? _hintTimer;

  bool get _isEditMode => widget.entry != null;
  bool get _canSave => _charCount > 0;

  DateTime? get _newEntryCreatedAt {
    final date = widget.initialDate;
    if (date == null) return null;
    final now = DateTime.now();
    return DateTime(date.year, date.month, date.day, now.hour, now.minute, now.second, now.millisecond);
  }

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry != null) {
      _inlineMedia.addAll(EditorContentUtils.inlineMediaFromEntry(entry));
      _fontFamily = entry.fontFamily;
      _fontSize = entry.fontSize;
      _textColor = entry.textColor;
      _backgroundColor = entry.backgroundColor;
      _backgroundImage = entry.backgroundImage;
    }
    final parsed = EditorContentUtils.parseForEdit(entry);
    final plain = EditorContentUtils.syncMediaMarkers(parsed.plain, _inlineMedia);
    _contentController = StyledTextController(
      text: plain,
      spans: parsed.spans,
      lineStyles: parsed.lineStyles,
    );
    _contentController.inlineMedia = _inlineMedia;
    _prevText = plain;
    _contentFocusNode = FocusNode();
    _charCount = plain.trim().length;
    _initialSnapshot = _currentSnapshot();

    _contentController.addListener(_onTextChanged);
    _contentController.addListener(_onSelectionChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _contentFocusNode.requestFocus();
    });
  }

  void _onSelectionChanged() {
    final has = _contentController.hasSelection;

    if (has != _hasSelection) {
      setState(() {
        _hasSelection = has;
        if (has) _showSelectionHint = false;
      });
      if (has) _hintTimer?.cancel();
    }

    if (!_formatBrushActive) return;

    _formatBrushCanApplyTimer?.cancel();
    _formatBrushCanApplyTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted || !_formatBrushActive) return;
      final canApply = _canApplyFormatBrushTo(_contentController.selection);
      if (canApply == _formatBrushCanApply) return;
      setState(() => _formatBrushCanApply = canApply);
    });
  }

  bool _selectionMatchesCaptured(TextSelection sel, TextSelection captured) {
    if (captured.isCollapsed && sel.isCollapsed) {
      return captured.baseOffset == sel.baseOffset;
    }
    return !captured.isCollapsed &&
        sel.end > sel.start &&
        sel.start == captured.start &&
        sel.end == captured.end;
  }

  bool _canApplyFormatBrushTo(TextSelection sel) {
    final captured = _formatBrushCapturedRange;
    if (captured == null) return false;
    return sel.isValid && sel.end > sel.start && !_selectionMatchesCaptured(sel, captured);
  }

  void _applyFormatBrushToSelection({required bool showAppliedMessage}) {
    _contentController.clearSavedSelection();
    if (!_contentController.applyCopiedFormatToSelection()) return;

    _onTextChanged();
    HapticFeedback.lightImpact();

    if (!_formatBrushSticky) {
      _cancelFormatBrush();
    } else {
      setState(() => _formatBrushCanApply = false);
    }

    if (showAppliedMessage && mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.formatPainterApplied),
          duration: const Duration(milliseconds: 1400),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _cancelFormatBrush() {
    _contentController.clearCopiedFormat();
    setState(() {
      _formatBrushActive = false;
      _formatBrushSticky = false;
      _formatBrushCanApply = false;
      _formatBrushCapturedRange = null;
    });
  }

  void _showFormatBrushSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _onFormatBrush() {
    _contentController.rememberSelection();
    final now = DateTime.now();
    final isQuickSecondTap = _formatBrushActive &&
        _lastFormatBrushTap != null &&
        now.difference(_lastFormatBrushTap!) < const Duration(milliseconds: 450);
    _lastFormatBrushTap = now;

    if (_formatBrushActive) {
      if (isQuickSecondTap) {
        setState(() => _formatBrushSticky = !_formatBrushSticky);
        HapticFeedback.selectionClick();
        final l10n = AppLocalizations.of(context);
        _showFormatBrushSnackBar(
          _formatBrushSticky ? l10n.formatPainterStickyOn : l10n.formatPainterActive,
        );
        return;
      }

      if (_canApplyFormatBrushTo(_contentController.selection)) {
        _applyFormatBrushToSelection(showAppliedMessage: true);
        return;
      }

      _cancelFormatBrush();
      return;
    }

    if (_contentController.text.trim().isEmpty) {
      _triggerSelectionHint();
      return;
    }

    final capturedSelection = _contentController.selection;
    if (!capturedSelection.isValid) {
      _triggerSelectionHint();
      return;
    }

    if (!_contentController.captureFormatFromSelection()) {
      _triggerSelectionHint();
      return;
    }

    if (!capturedSelection.isCollapsed) {
      _contentController.clearSavedSelection();
      _contentController.value = _contentController.value.copyWith(
        selection: TextSelection.collapsed(offset: capturedSelection.end),
      );
    } else {
      _contentController.clearSavedSelection();
    }

    setState(() {
      _formatBrushActive = true;
      _formatBrushSticky = false;
      _formatBrushCanApply = false;
      _formatBrushCapturedRange = capturedSelection;
      _hasSelection = false;
      _showSelectionHint = false;
    });
    HapticFeedback.selectionClick();

    final l10n = AppLocalizations.of(context);
    _showFormatBrushSnackBar(l10n.formatPainterCaptured);
  }

  void _triggerSelectionHint() {
    _hintTimer?.cancel();
    setState(() => _showSelectionHint = true);
    _hintTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showSelectionHint = false);
    });
  }

  void _dismissSelectionHint() {
    _hintTimer?.cancel();
    if (_showSelectionHint) setState(() => _showSelectionHint = false);
  }

  String _currentSnapshot() {
    final entry = widget.entry;
    final metaTitle = entry?.title ?? '';
    final metaTags = entry?.tags.join(',') ?? '';
    final metaMood = entry?.mood ?? 3;
    final metaImportance = entry?.importance ?? 0;
    return '$metaTitle|${_contentController.text}|'
        '${InlineStyleCodec.spansFingerprint(_contentController.spans)}|$metaMood|$metaImportance|$metaTags|'
        '$_fontFamily|$_fontSize|$_textColor|$_backgroundColor|$_backgroundImage|'
        '${_inlineMedia.map((m) => "${m.type}:${m.displayName}:${m.filePath}").join(";")}|'
        '${EditorContentUtils.paragraphFingerprint(_contentController.lineStyles)}';
  }

  void _onTextChanged() {
    final text = _contentController.text;
    final synced = EditorContentUtils.syncInlineMedia(_prevText, text, _inlineMedia);
    if (synced.length != _inlineMedia.length) {
      _inlineMedia
        ..clear()
        ..addAll(synced);
      _contentController.setInlineMedia(_inlineMedia);
    }
    _prevText = text;

    final count = text.trim().length;
    final changed = _currentSnapshot() != _initialSnapshot;
    if (count != _charCount || changed != _hasChanges) {
      setState(() {
        _charCount = count;
        _hasChanges = changed;
      });
    }
  }

  Future<void> _insertInlineMedia(EditorMediaItem item, String marker) async {
    final persistedPath = await EditorContentUtils.persistMediaFile(item.filePath);
    final persisted = EditorMediaItem(
      type: item.type,
      displayName: item.displayName,
      filePath: persistedPath,
    );
    if (!mounted) return;

    final text = _contentController.text;
    final sel = _contentController.selection;
    final start = sel.isValid ? sel.start : text.length;
    final index = EditorContentUtils.markerIndexBefore(text, start);
    setState(() {
      _inlineMedia.insert(index, persisted);
      _contentController.setInlineMedia(_inlineMedia);
      _contentController.insertMediaMarker(marker);
      _prevText = _contentController.text;
    });
    _onTextChanged();
    HapticFeedback.lightImpact();
  }

  void _notifyChanged() {
    final changed = _currentSnapshot() != _initialSnapshot;
    if (changed != _hasChanges) setState(() => _hasChanges = changed);
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _formatBrushCanApplyTimer?.cancel();
    _recordingTimer?.cancel();
    _contentController.dispose();
    _contentFocusNode.dispose();
    _recorder.dispose();
    super.dispose();
  }

  void _applyInlineStyle({
    String? fontFamily,
    double? fontSize,
    double? fontSizeDelta,
    String? textColor,
    String? highlightColor,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    bool clearFormatting = false,
  }) {
    bool ok = false;
    if (clearFormatting) {
      ok = _contentController.clearFormatting();
    } else if (fontFamily != null) {
      ok = _contentController.applyFont(fontFamily);
    } else if (fontSizeDelta != null) {
      ok = _contentController.adjustFontSizeDelta(fontSizeDelta, baseFontSize: _fontSize);
    } else if (fontSize != null) {
      ok = _contentController.applySize(fontSize);
    } else if (textColor != null) {
      ok = _contentController.applyColor(textColor);
    } else if (highlightColor != null) {
      ok = _contentController.applyHighlight(highlightColor);
    } else if (bold == true) {
      ok = _contentController.toggleBold();
    } else if (italic == true) {
      ok = _contentController.toggleItalic();
    } else if (underline == true) {
      ok = _contentController.toggleUnderline();
    } else if (strikethrough == true) {
      ok = _contentController.toggleStrikethrough();
    }

    if (!ok) {
      _triggerSelectionHint();
      return;
    }
    if (fontSize != null) setState(() => _fontSize = fontSize);
    setState(() {});
    _onTextChanged();
    HapticFeedback.selectionClick();
  }

  void _toggleQuote() {
    if (!_contentController.toggleQuoteOnLines()) {
      _triggerSelectionHint();
      return;
    }
    setState(() {});
    _onTextChanged();
    HapticFeedback.selectionClick();
  }

  void _setParagraphAlign(String align) {
    if (!_contentController.setAlignOnLines(align)) {
      _triggerSelectionHint();
      return;
    }
    setState(() {});
    _onTextChanged();
    HapticFeedback.selectionClick();
  }

  void _applyBackgroundChange({String? backgroundColor, String? backgroundImage}) {
    setState(() {
      if (backgroundColor != null) _backgroundColor = backgroundColor.isEmpty ? null : backgroundColor;
      if (backgroundImage != null) _backgroundImage = backgroundImage.isEmpty ? null : backgroundImage;
    });
    _notifyChanged();
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.discardEditTitle),
        content: Text(l10n.discardEditMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.leave, style: const TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  void _save() async {
    final plain = _contentController.text;
    if (plain.trim().isEmpty) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.writeSomethingFirst)),
      );
      return;
    }
    final content = EditorContentUtils.finalizeContent(
      plain,
      _contentController.spans,
      _contentController.lineStyles,
    );
    final provider = context.read<JournalProvider>();
    HapticFeedback.mediumImpact();

    final media = EditorContentUtils.toAttachments(_inlineMedia);
    final todos = EditorContentUtils.parseTodosFromContent(content);
    final images = media.where((m) => m.type == 'image').map((m) => m.path).toList();
    final recordings = media.where((m) => m.type == 'audio').map((m) => m.path).toList();

    final existing = _isEditMode ? (provider.getEntryById(widget.entry!.id) ?? widget.entry!) : null;
    final title = existing?.title ?? '';
    final tags = existing?.tags ?? const <String>[];
    final mood = existing?.mood ?? 3;
    final importance = existing?.importance ?? 0;

    String entryId;
    if (_isEditMode) {
      await provider.updateEntry(
        widget.entry!.id, content,
        title: title, tags: tags, mood: mood, importance: importance,
        fontFamily: _fontFamily, fontSize: _fontSize, textColor: _textColor,
        backgroundColor: _backgroundColor, backgroundImage: _backgroundImage,
        media: media, images: images, recordings: recordings, todos: todos,
      );
      entryId = widget.entry!.id;
    } else {
      entryId = await provider.createEntry(
        content,
        title: title, tags: tags, mood: mood, importance: importance,
        fontFamily: _fontFamily, fontSize: _fontSize, textColor: _textColor,
        backgroundColor: _backgroundColor, backgroundImage: _backgroundImage,
        media: media, images: images, recordings: recordings, todos: todos,
        createdAt: _newEntryCreatedAt,
      );
    }
    if (mounted) {
      if (_isEditMode && widget.popOnSave) {
        Navigator.pop(context);
        return;
      }
      final entry = provider.getEntryById(entryId);
      if (entry != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => EntryDetailPage(entry: entry)));
      } else {
        Navigator.pop(context);
      }
    }
  }

  void _showEmojiSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.paddingOf(ctx).bottom),
        child: EditorEmojiPanel(
          onEmojiSelected: (emoji) {
            final text = _contentController.text;
            final sel = _contentController.selection;
            final offset = sel.isValid ? sel.start : text.length;
            final end = sel.isValid ? sel.end : offset;
            _contentController.value = TextEditingValue(
              text: text.replaceRange(offset, end, emoji),
              selection: TextSelection.collapsed(offset: offset + emoji.length),
            );
            _onTextChanged();
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  Future<void> _pickImageFrom(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        _insertInlineMedia(
          EditorMediaItem(
            type: 'image',
            displayName: EditorMediaItem.fileNameFromPath(picked.path),
            filePath: picked.path,
          ),
          StyledTextController.imgMarker,
        );
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.pickImageFailedMessage('$e'))),
        );
      }
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        final sheetL10n = AppLocalizations.of(ctx);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(sheetL10n.gallery),
                onTap: () { Navigator.pop(ctx); _pickImageFrom(ImageSource.gallery); },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(sheetL10n.camera),
                onTap: () { Navigator.pop(ctx); _pickImageFrom(ImageSource.camera); },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'aac', 'ogg', 'm4a', 'flac'],
        allowMultiple: true,
      );
      if (result != null && result.files.isNotEmpty) {
        for (final file in result.files) {
          if (file.path != null) {
            _insertInlineMedia(
              EditorMediaItem(
                type: 'audio',
                displayName: EditorMediaItem.fileNameFromPath(file.path!),
                filePath: file.path!,
              ),
              StyledTextController.audMarker,
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.pickAudioFailedMessage('$e'))),
        );
      }
    }
  }

  Future<void> _startRecording() async {
    try {
      if (!await _recorder.hasPermission()) {
        if (mounted) {
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.microphonePermissionRequired)),
          );
        }
        return;
      }
      final path = '${Directory.systemTemp.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(), path: path);
      _recordingDuration = Duration.zero;
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _recordingDuration += const Duration(seconds: 1));
      });
      setState(() => _isRecording = true);
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.recordFailedMessage('$e'))),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      _recordingTimer?.cancel();
      final path = await _recorder.stop();
      if (path != null) {
        _insertInlineMedia(
          EditorMediaItem(
            type: 'audio',
            displayName: EditorMediaItem.fileNameFromPath(path),
            filePath: path,
          ),
          StyledTextController.audMarker,
        );
        setState(() {
          _isRecording = false;
          _recordingDuration = Duration.zero;
        });
      } else {
        setState(() { _isRecording = false; _recordingDuration = Duration.zero; });
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.stopRecordFailedMessage('$e'))),
        );
      }
    }
  }

  void _onAudioPressed() => _isRecording ? _stopRecording() : _showAudioOptions();

  void _showAudioOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        final sheetL10n = AppLocalizations.of(ctx);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.upload_file),
                title: Text(sheetL10n.uploadAudio),
                onTap: () { Navigator.pop(ctx); _pickAudioFile(); },
              ),
              ListTile(
                leading: const Icon(Icons.mic),
                title: Text(sheetL10n.recordAudioAction),
                onTap: () { Navigator.pop(ctx); _startRecording(); },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addTodo() async {
    final c = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final dialogL10n = AppLocalizations.of(ctx);
        return AlertDialog(
          title: Text(dialogL10n.addTodo),
          content: TextField(
            controller: c,
            autofocus: true,
            decoration: InputDecoration(
              hintText: dialogL10n.todoContentHint,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(dialogL10n.cancel)),
            TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(dialogL10n.add)),
          ],
        );
      },
    );
    if (result != null && result.isNotEmpty) {
      _contentController.insertTodoMarker(result);
      _prevText = _contentController.text;
      _onTextChanged();
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (!context.mounted) return;
        if (shouldPop) Navigator.pop(context);
      },
      child: Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final shouldPop = await _onWillPop();
              if (!mounted) return;
              if (shouldPop) navigator.pop();
            },
          ),
          title: Text(_isEditMode ? l10n.editEntry : l10n.createEntry,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(
                onPressed: _canSave ? _save : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  disabledBackgroundColor: theme.colorScheme.surfaceContainerHighest,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(l10n.save, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EditorSelectionHint(
                      visible: _showSelectionHint,
                      onDismiss: _dismissSelectionHint,
                    ),
                    if (_showSelectionHint) const SizedBox(height: 8),
                    Expanded(
                      child: EditorContentArea(
                        contentController: _contentController,
                        contentFocusNode: _contentFocusNode,
                        fontSize: _fontSize,
                        fontFamily: _fontFamily,
                        textColor: _textColor,
                        showLineNumbers: _showLineNumbers,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            KeyboardBottomInset(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isRecording)
                    EditorRecordingBanner(duration: _recordingDuration, onStop: _stopRecording),
                  if (_formatBrushActive)
                    EditorFormatBrushBanner(
                      sticky: _formatBrushSticky,
                      canApply: _formatBrushCanApply,
                      onApply: () => _applyFormatBrushToSelection(showAppliedMessage: true),
                      onCancel: _cancelFormatBrush,
                    ),
                  EditorFormatToolbar(
                    hasSelection: _hasSelection,
                    fontSize: _fontSize,
                    backgroundColor: _backgroundColor,
                    backgroundImage: _backgroundImage,
                    isRecording: _isRecording,
                    showLineNumbers: _showLineNumbers,
                    onRememberSelection: _contentController.rememberSelection,
                    onApplyInlineStyle: _applyInlineStyle,
                    onBackgroundChanged: _applyBackgroundChange,
                    onAddTodo: _addTodo,
                    onPickImage: _showImageOptions,
                    onAudioPressed: _onAudioPressed,
                    onEmoji: _showEmojiSheet,
                    onToggleLineNumbers: () => setState(() => _showLineNumbers = !_showLineNumbers),
                    onToggleQuote: _toggleQuote,
                    onSetParagraphAlign: _setParagraphAlign,
                    onFormatPanelOpened: () {},
                    onFormatPanelClosed: _contentController.clearSavedSelection,
                    onDismissKeyboard: () => FocusScope.of(context).unfocus(),
                    formatBrushActive: _formatBrushActive,
                    onFormatBrush: _onFormatBrush,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
