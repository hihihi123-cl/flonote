import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/journal_provider.dart';
import '../models/journal_entry.dart';
import '../models/media_attachment.dart';
import '../utils/theme.dart';
import '../utils/app_fonts.dart';
import '../utils/paragraph_content_renderer.dart';
import '../utils/content_preview_utils.dart';
import '../widgets/editor/editor_meta_bar.dart';
import '../widgets/editor/editor_tag_panel.dart';
import '../widgets/importance_badge.dart';
import '../widgets/editor/inline_media_embeds.dart';
import '../l10n/app_localizations.dart';
import 'entry_editor_page.dart';

class EntryDetailPage extends StatefulWidget {
  final JournalEntry entry;

  const EntryDetailPage({super.key, required this.entry});

  @override
  State<EntryDetailPage> createState() => _EntryDetailPageState();
}

class _EntryDetailPageState extends State<EntryDetailPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late TextEditingController _titleController;
  late FocusNode _titleFocusNode;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry.title);
    _titleFocusNode = FocusNode();
    _titleFocusNode.addListener(_onTitleFocusChanged);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: const ElasticOutCurve(0.9),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: const Interval(0.1, 0.5, curve: Curves.easeOut)),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _titleFocusNode.removeListener(_onTitleFocusChanged);
    _titleFocusNode.dispose();
    _titleController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onTitleFocusChanged() {
    if (!_titleFocusNode.hasFocus && mounted) {
      final entry = context.read<JournalProvider>().getEntryById(widget.entry.id) ?? widget.entry;
      _saveTitle(entry);
    }
  }

  void _syncTitleField(JournalEntry entry) {
    if (_titleFocusNode.hasFocus) return;
    if (_titleController.text != entry.title) {
      _titleController.text = entry.title;
    }
  }

  Future<void> _saveTitle(JournalEntry entry) async {
    final next = _titleController.text.trim();
    if (next == entry.title) return;
    await context.read<JournalProvider>().updateEntry(entry.id, entry.content, title: next);
  }

  Future<void> _updateMood(JournalEntry entry, int mood) async {
    if (mood == entry.mood) return;
    await context.read<JournalProvider>().updateEntry(entry.id, entry.content, mood: mood);
  }

  Future<void> _updateImportance(JournalEntry entry, int importance) async {
    if (importance == entry.importance) return;
    await context.read<JournalProvider>().updateEntry(entry.id, entry.content, importance: importance);
  }

  Future<void> _updateTags(JournalEntry entry, List<String> tags) async {
    await context.read<JournalProvider>().updateEntry(entry.id, entry.content, tags: tags);
  }

  void _showTagSheet(JournalEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.paddingOf(ctx).bottom),
        child: SingleChildScrollView(
          child: EditorTagPanel(
            selectedTags: entry.tags,
            onTagsChanged: (tags) => _updateTags(entry, tags),
          ),
        ),
      ),
    );
  }

  int _charCount(JournalEntry entry) =>
      ContentPreviewUtils.stripAllMarkers(entry.content).trim().length;

  Color? _parseHexColor(String? hex) {
    if (hex == null) return null;
    if (hex == 'transparent') return Colors.transparent;
    final val = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
    if (val == null) return null;
    return Color(val);
  }

  TextStyle _baseTextStyle(ThemeData theme, JournalEntry entry) {
    var style = TextStyle(
      fontSize: entry.fontSize,
      height: 1.7,
      color: _parseHexColor(entry.textColor) ?? theme.colorScheme.onSurface,
    );
    return AppFonts.applyToStyle(entry.fontFamily, style);
  }

  List<MediaAttachment> _orderedMedia(JournalEntry entry) {
    if (entry.media.isNotEmpty) {
      return entry.media.where((m) => m.type == 'image' || m.type == 'audio').toList();
    }
    final items = <MediaAttachment>[];
    for (final path in entry.images) {
      items.add(MediaAttachment(type: 'image', path: path, displayName: path.split('/').last));
    }
    for (final path in entry.recordings) {
      items.add(MediaAttachment(type: 'audio', path: path, displayName: path.split('/').last));
    }
    return items;
  }

  String _resolveImagePath(
    RegExpMatch match,
    JournalEntry entry,
    List<MediaAttachment> ordered,
    int mediaIdx,
  ) {
    final legacy = match.group(2) ?? '';
    if (legacy.isNotEmpty) {
      var v = legacy;
      final wMatch = RegExp(r'\|w:(\d+)$').firstMatch(v);
      if (wMatch != null) v = v.substring(0, v.length - wMatch.group(0)!.length);
      if (v.contains('\\') || v.contains('/') || v.contains(':')) return v;
    }
    if (mediaIdx < ordered.length && ordered[mediaIdx].type == 'image') {
      return ordered[mediaIdx].path;
    }
    final imgOnly = ordered.where((m) => m.type == 'image').toList();
    final imgOrdinal = ordered.take(mediaIdx).where((m) => m.type == 'image').length;
    if (imgOrdinal < imgOnly.length) return imgOnly[imgOrdinal].path;
    if (imgOrdinal < entry.images.length) return entry.images[imgOrdinal];
    return '';
  }

  String _resolveAudioPath(
    RegExpMatch match,
    JournalEntry entry,
    List<MediaAttachment> ordered,
    int mediaIdx,
  ) {
    final legacy = match.group(2) ?? '';
    if (legacy.isNotEmpty &&
        (legacy.contains('\\') || legacy.contains('/') || legacy.contains(':'))) {
      return legacy;
    }
    if (mediaIdx < ordered.length && ordered[mediaIdx].type == 'audio') {
      return ordered[mediaIdx].path;
    }
    final audOnly = ordered.where((m) => m.type == 'audio').toList();
    final audOrdinal = ordered.take(mediaIdx).where((m) => m.type == 'audio').length;
    if (audOrdinal < audOnly.length) return audOnly[audOrdinal].path;
    if (audOrdinal < entry.recordings.length) return entry.recordings[audOrdinal];
    return '';
  }

  List<Widget> _buildContentWidgets(String content, ThemeData theme, JournalEntry entry) {
    final base = _baseTextStyle(theme, entry);
    final markerRegex = RegExp(r'\[(image|audio|img|aud|todo):?([^\]]*)\]');
    final orderedMedia = _orderedMedia(entry);
    final segments = <Widget>[];
    int lastEnd = 0;
    int mediaIdx = 0;

    final matches = markerRegex.allMatches(content).toList();
    int i = 0;
    while (i < matches.length) {
      final m = matches[i];
      final type = m.group(1)!;

      if (type == 'image' || type == 'img') {
        final group = <RegExpMatch>[m];
        int j = i + 1;
        while (j < matches.length) {
          final t = matches[j].group(1)!;
          if (t == 'image' || t == 'img') {
            final between = content.substring(group.last.end, matches[j].start);
            if (between.trim().isEmpty) {
              group.add(matches[j]);
              j++;
            } else {
              break;
            }
          } else {
            break;
          }
        }

        if (m.start > lastEnd) {
          segments.add(ParagraphContentRenderer.buildSelectableBlock(
            content.substring(lastEnd, m.start),
            base,
          ));
        }

        segments.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: group.map((gm) {
                final idx = mediaIdx;
                mediaIdx++;
                final imgPath = _resolveImagePath(gm, entry, orderedMedia, idx);
                if (imgPath.isEmpty) {
                  return Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.broken_image_rounded, color: Colors.grey),
                  );
                }
                return InlineImageEmbed(path: imgPath, block: true);
              }).toList(),
            ),
          ),
        );

        lastEnd = group.last.end;
        i = j;
        continue;
      } else if (type == 'audio' || type == 'aud') {
        if (m.start > lastEnd) {
          segments.add(ParagraphContentRenderer.buildSelectableBlock(
            content.substring(lastEnd, m.start),
            base,
          ));
        }
        final audPath = _resolveAudioPath(m, entry, orderedMedia, mediaIdx);
        mediaIdx++;
        if (audPath.isNotEmpty) {
          final name = audPath.split('\\').last.split('/').last;
          segments.add(InlineAudioEmbed(path: audPath, label: name));
        }
        lastEnd = m.end;
      } else if (type == 'todo') {
        if (m.start > lastEnd) {
          segments.add(ParagraphContentRenderer.buildSelectableBlock(
            content.substring(lastEnd, m.start),
            base,
          ));
        }
        lastEnd = m.end;
      }

      i++;
    }

    if (lastEnd < content.length) {
      segments.add(ParagraphContentRenderer.buildSelectableBlock(
        content.substring(lastEnd),
        base,
      ));
    }

    if (segments.isEmpty) {
      segments.add(ParagraphContentRenderer.buildSelectableBlock(content, base));
    }

    return segments;
  }

  Color? _parseBgColor(String? hex) {
    if (hex == null) return null;
    try {
      if (hex == 'transparent') return Colors.transparent;
      final val = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
      if (val == null) return null;
      return Color(val);
    } catch (_) {
      return null;
    }
  }

  Widget _buildTodoItem(TodoItem todo, JournalEntry entry) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        final updatedTodos = entry.todos.map((t) {
          return t == todo ? t.copyWith(isDone: !t.isDone) : t;
        }).toList();
        context.read<JournalProvider>().updateEntry(
          entry.id,
          entry.content,
          todos: updatedTodos,
        );
        HapticFeedback.lightImpact();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              todo.isDone ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
              size: 22,
              color: todo.isDone ? AppTheme.successColor : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                todo.text,
                style: TextStyle(
                  fontSize: 14,
                  decoration: todo.isDone ? TextDecoration.lineThrough : null,
                  color: todo.isDone ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToEditor(BuildContext context) {
    final live = context.read<JournalProvider>().getEntryById(widget.entry.id) ?? widget.entry;
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => EntryEditorPage(entry: live, popOnSave: true),
        transitionsBuilder: (_, animation, _, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final entry = context.watch<JournalProvider>().getEntryById(widget.entry.id) ?? widget.entry;
    _syncTitleField(entry);
    final dateStr = DateFormat('yyyy/MM/dd HH:mm').format(entry.createdAt);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(entry.title.isNotEmpty ? entry.title : l10n.entryUntitled,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        actions: [
          IconButton(
            icon: Icon(
              entry.isPinned ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: entry.isPinned ? AppTheme.accentColor : null,
            ),
            tooltip: entry.isPinned ? l10n.unpinEntry : l10n.pinEntry,
            onPressed: () {
              context.read<JournalProvider>().togglePinEntry(entry.id);
              HapticFeedback.lightImpact();
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.edit,
            onPressed: () => _navigateToEditor(context),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (value) {
              switch (value) {
                case 'delete':
                  _showDeleteConfirmation(context, entry, l10n);
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, size: 20, color: AppTheme.errorColor),
                    const SizedBox(width: 12),
                    Text(l10n.delete, style: TextStyle(color: AppTheme.errorColor)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _parseBgColor(entry.backgroundColor) ?? theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1), width: 1),
                    boxShadow: AppTheme.mediumShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        if (entry.backgroundImage != null)
                          Positioned.fill(
                            child: Image.file(
                              File(entry.backgroundImage!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox.shrink(),
                            ),
                          ),
                        Container(
                          decoration: BoxDecoration(
                            color: entry.backgroundImage != null
                                ? Colors.black.withValues(alpha: 0.25)
                                : Colors.transparent,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextField(
                                      controller: _titleController,
                                      focusNode: _titleFocusNode,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _saveTitle(entry),
                                      maxLines: 2,
                                      minLines: 1,
                                      decoration: InputDecoration(
                                        hintText: l10n.title,
                                        hintStyle: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        height: 1.35,
                                        color: entry.backgroundImage != null
                                            ? Colors.white
                                            : theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        EditorTitleControls(
                                          selectedMood: entry.mood,
                                          selectedImportance: entry.importance,
                                          selectedTags: entry.tags,
                                          onMoodChanged: (m) => _updateMood(entry, m),
                                          onImportanceChanged: (level) => _updateImportance(entry, level),
                                          onEditTags: () => _showTagSheet(entry),
                                          onDark: entry.backgroundImage != null,
                                        ),
                                        const Spacer(),
                                        Text(
                                          l10n.charCountLabel(_charCount(entry)),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
                                          ),
                                        ),
                                      ],
                                    ),
                                    EditorTagChips(tags: entry.tags),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        if (entry.importance > 0) ...[
                                          ImportanceBadge(importance: entry.importance, size: 16),
                                          const SizedBox(width: 6),
                                          Text(
                                            l10n.importanceLabel(entry.importance),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: theme.colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                        ],
                                        if (entry.isPinned) ...[
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: AppTheme.accentColor.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Icon(Icons.bookmark_rounded, size: 14, color: AppTheme.accentColor),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        Text(
                                          dateStr,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: theme.colorScheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ..._buildContentWidgets(entry.content, theme, entry),
                                    if (entry.todos.isNotEmpty) ...[
                                      const SizedBox(height: 16),
                                      ...entry.todos.map((todo) => _buildTodoItem(todo, entry)),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.entryDetailFooter,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, JournalEntry entry, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.deleteEntry),
        content: Text(l10n.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<JournalProvider>().deleteEntry(entry.id);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}