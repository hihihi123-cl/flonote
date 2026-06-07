import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/journal_provider.dart';
import '../models/journal_entry.dart';
import '../utils/theme.dart';
import '../l10n/app_localizations.dart';
import '../screens/entry_detail_page.dart';
import '../screens/entry_editor_page.dart';
import '../utils/color_utils.dart';
import '../utils/content_preview_utils.dart';
import 'compact_tag_row.dart';
import 'importance_badge.dart';
import 'mood_icon.dart';

Color? _entryBackgroundColor(JournalEntry entry) {
  final hex = entry.backgroundColor;
  if (hex == null) return null;
  if (hex == 'transparent') return Colors.transparent;
  return parseHexColor(hex.startsWith('#') ? hex : '#$hex');
}

class _PreviewSpanCache {
  static const _maxEntries = 256;
  static final _cache = <String, TextSpan>{};

  static TextSpan get(JournalEntry entry, Color fallbackColor) {
    final key = '${entry.id}:${entry.updatedAt.millisecondsSinceEpoch}:${fallbackColor.toARGB32()}';
    final cached = _cache[key];
    if (cached != null) return cached;

    if (_cache.length >= _maxEntries) {
      _cache.remove(_cache.keys.first);
    }

    final span = ContentPreviewUtils.previewSpan(entry, fallbackColor);
    _cache[key] = span;
    return span;
  }

  static void invalidate(String entryId) {
    _cache.removeWhere((key, _) => key.startsWith('$entryId:'));
  }
}

class EntriesListWidget extends StatefulWidget {
  final ScrollController scrollController;
  final String? dateFilterKey;
  final String? focusEntryId;
  final VoidCallback? onFocusHandled;

  const EntriesListWidget({
    super.key,
    required this.scrollController,
    this.dateFilterKey,
    this.focusEntryId,
    this.onFocusHandled,
  });

  @override
  State<EntriesListWidget> createState() => _EntriesListWidgetState();
}

class _EntriesListWidgetState extends State<EntriesListWidget> {
  final _entryKeys = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    _scheduleScrollToFocus();
  }

  @override
  void didUpdateWidget(EntriesListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.dateFilterKey != oldWidget.dateFilterKey) {
      if (widget.scrollController.hasClients) {
        widget.scrollController.jumpTo(0);
      }
    }
    if (widget.focusEntryId != null &&
        widget.focusEntryId != oldWidget.focusEntryId) {
      _scheduleScrollToFocus();
    }
  }

  void _scheduleScrollToFocus({int attempt = 0}) {
    final entryId = widget.focusEntryId;
    if (entryId == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _entryKeys[entryId];
      final targetContext = key?.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          alignment: 0.12,
        );
        widget.onFocusHandled?.call();
      } else if (attempt < 6) {
        _scheduleScrollToFocus(attempt: attempt + 1);
      } else {
        widget.onFocusHandled?.call();
      }
    });
  }

  GlobalKey _keyForEntry(String entryId) =>
      _entryKeys.putIfAbsent(entryId, GlobalKey.new);

  @override
  Widget build(BuildContext context) {
    return Selector<JournalProvider, int>(
      selector: (_, provider) => provider.entriesVersion,
      builder: (context, _, child) {
        final entries = context.read<JournalProvider>().entriesForDateKey(widget.dateFilterKey);

        if (entries.isEmpty) {
          return _buildEmptyState(context);
        }

        final showTimeOnly = widget.dateFilterKey != null;

        return ListView.builder(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          cacheExtent: 600,
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            final isFocused = widget.focusEntryId == entry.id;

            return KeyedSubtree(
              key: _keyForEntry(entry.id),
              child: RepaintBoundary(
                child: _JournalEntryCard(
                  entry: entry,
                  showTimeOnly: showTimeOnly,
                  isFocused: isFocused,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.edit_note_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            l10n.noEntries,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.noEntriesHint,
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _JournalEntryCard extends StatelessWidget {
  final JournalEntry entry;
  final bool showTimeOnly;
  final bool isFocused;

  const _JournalEntryCard({
    required this.entry,
    required this.showTimeOnly,
    required this.isFocused,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.read<JournalProvider>();
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final onSurfaceVariant = Theme.of(context).colorScheme.onSurfaceVariant;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final outlineColor = Theme.of(context).colorScheme.outline;

    final timeString = showTimeOnly
        ? DateFormat('HH:mm').format(entry.createdAt)
        : l10n.formatEntryListTimestamp(entry.createdAt);

    Widget inner = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 176),
        child: ClipRect(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        MoodIcon(mood: entry.mood, size: MoodIconSizes.card, showBackdrop: true),
                        if (entry.importance > 0) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message: AppLocalizations.of(context).importanceLabel(entry.importance),
                            child: ImportanceBadge(importance: entry.importance, size: 15),
                          ),
                        ],
                        if (entry.isPinned) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: AppTheme.accentColor.withValues(alpha: 0.2), width: 1),
                            ),
                            child: Icon(Icons.bookmark_rounded, size: 12, color: AppTheme.accentColor),
                          ),
                        ],
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            timeString,
                            style: TextStyle(
                              fontSize: 11,
                              color: onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_horiz_rounded, size: 18, color: onSurfaceVariant),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onSelected: (value) => _handleMenuAction(context, value, entry, provider, l10n),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    itemBuilder: (context) => [
                      _buildPopupMenuItem('pin', entry.isPinned ? Icons.bookmark_border_rounded : Icons.bookmark_rounded, entry.isPinned ? l10n.unpinEntry : l10n.pinEntry),
                      _buildPopupMenuItem('edit', Icons.edit_outlined, l10n.edit),
                      _buildPopupMenuItem('delete', Icons.delete_outline_rounded, l10n.delete, isDestructive: true),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (entry.title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    entry.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                      color: onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Expanded(
                child: Text.rich(
                  _PreviewSpanCache.get(entry, onSurface),
                  maxLines: entry.title.isNotEmpty ? 2 : 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                CompactTagRow(tags: entry.tags),
              ],
            ],
          ),
        ),
      ),
    );

    Widget body = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, _, _) => EntryDetailPage(entry: entry),
              transitionsBuilder: (_, animation, _, child) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    ),
                    child: child,
                  ),
                );
              },
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        },
        onLongPress: () => _showDeleteConfirmation(context, entry, provider, l10n),
        child: inner,
      ),
    );

    final bgColor = _entryBackgroundColor(entry) ?? surfaceColor;
    final bgImage = entry.backgroundImage;
    final hasBgImage = bgImage != null && bgImage.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: hasBgImage ? surfaceColor : bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFocused
              ? AppTheme.primaryColor.withValues(alpha: 0.55)
              : outlineColor.withValues(alpha: 0.1),
          width: isFocused ? 1.5 : 1,
        ),
        boxShadow: isFocused ? AppTheme.mediumShadow : AppTheme.softShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            if (hasBgImage)
              Positioned.fill(
                child: Image.file(
                  File(bgImage),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            if (hasBgImage)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                  ),
                ),
              ),
            body,
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(String value, IconData icon, String text, {bool isDestructive = false}) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isDestructive ? AppTheme.errorColor : null,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: isDestructive ? AppTheme.errorColor : null,
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(BuildContext context, String action, JournalEntry entry, JournalProvider provider, AppLocalizations l10n) {
    switch (action) {
      case 'pin':
        provider.togglePinEntry(entry.id);
        break;
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EntryEditorPage(entry: entry)),
        );
        break;
      case 'delete':
        _showDeleteConfirmation(context, entry, provider, l10n);
        break;
    }
  }

  void _showDeleteConfirmation(BuildContext context, JournalEntry entry, JournalProvider provider, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(l10n.deleteEntry),
        content: Text(l10n.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              _PreviewSpanCache.invalidate(entry.id);
              provider.deleteEntry(entry.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}
