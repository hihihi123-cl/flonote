import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../l10n/app_localizations.dart';
import '../../models/editor_media_item.dart';
import '../../utils/theme.dart';

class EditorMediaSection extends StatefulWidget {
  final List<EditorMediaItem> items;
  final void Function(int index) onRemove;
  final void Function(int index) onToggleTodo;

  const EditorMediaSection({
    super.key,
    required this.items,
    required this.onRemove,
    required this.onToggleTodo,
  });

  @override
  State<EditorMediaSection> createState() => _EditorMediaSectionState();
}

class _EditorMediaSectionState extends State<EditorMediaSection> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingPath;
  StreamSubscription? _playerCompleteSub;

  @override
  void dispose() {
    _playerCompleteSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayback(String path) async {
    if (_playingPath == path) {
      await _audioPlayer.stop();
      setState(() => _playingPath = null);
      return;
    }
    await _playerCompleteSub?.cancel();
    await _audioPlayer.stop();
    await _audioPlayer.play(DeviceFileSource(path));
    _playerCompleteSub = _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingPath = null);
    });
    setState(() => _playingPath = path);
  }

  void _showImagePreview(String path) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(path), fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final imageItems = <int>[];
    final audioItems = <int>[];
    final todoItems = <int>[];

    for (int i = 0; i < widget.items.length; i++) {
      switch (widget.items[i].type) {
        case 'image':
          imageItems.add(i);
        case 'audio':
          audioItems.add(i);
        case 'todo':
          todoItems.add(i);
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.12)),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.04),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.08)),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.attach_file_rounded, size: 16, color: AppTheme.primaryColor),
                const SizedBox(width: 6),
                Text(
                  l10n.attachments,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryColor,
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    l10n.itemsCountLabel(widget.items.length),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (imageItems.isNotEmpty) ...[
                  _typeLabel(theme, l10n.imagesLabel, Icons.image_outlined),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: imageItems.map((i) => _buildImageTile(theme, i)).toList(),
                  ),
                  if (audioItems.isNotEmpty || todoItems.isNotEmpty) const SizedBox(height: 16),
                ],
                if (audioItems.isNotEmpty) ...[
                  _typeLabel(theme, l10n.audioLabel, Icons.audiotrack_rounded),
                  const SizedBox(height: 8),
                  ...audioItems.map((i) => _buildAudioTile(theme, i)),
                  if (todoItems.isNotEmpty) const SizedBox(height: 16),
                ],
                if (todoItems.isNotEmpty) ...[
                  _typeLabel(theme, l10n.tasksLabel, Icons.check_box_outlined),
                  const SizedBox(height: 8),
                  ...todoItems.map((i) => _buildTodoTile(theme, i)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeLabel(ThemeData theme, String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }

  Widget _buildImageTile(ThemeData theme, int index) {
    final item = widget.items[index];
    return GestureDetector(
      onTap: () => _showImagePreview(item.filePath),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(item.filePath),
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 80,
                height: 80,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.broken_image_outlined, size: 24),
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: () {
                widget.onRemove(index);
                HapticFeedback.lightImpact();
              },
              child: Container(
                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                padding: const EdgeInsets.all(2),
                child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioTile(ThemeData theme, int index) {
    final item = widget.items[index];
    final isPlaying = _playingPath == item.filePath;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _togglePlayback(item.filePath),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                size: 20,
                color: AppTheme.accentColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.audio_file_rounded, size: 16, color: AppTheme.accentColor),
          const SizedBox(width: 6),
          Expanded(
            child: Text(item.displayName, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface),
              overflow: TextOverflow.ellipsis),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
            onPressed: () {
              widget.onRemove(index);
              HapticFeedback.lightImpact();
            },
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoTile(ThemeData theme, int index) {
    final item = widget.items[index];
    final isDone = item.displayName.startsWith('✓');
    final text = isDone ? item.displayName.substring(1) : item.displayName;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => widget.onToggleTodo(index),
            child: Icon(
              isDone ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
              size: 22,
              color: isDone ? AppTheme.successColor : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                decoration: isDone ? TextDecoration.lineThrough : null,
                color: isDone ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.onSurface,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
            onPressed: () {
              widget.onRemove(index);
              HapticFeedback.lightImpact();
            },
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}
