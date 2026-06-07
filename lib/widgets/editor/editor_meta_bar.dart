import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/importance_style.dart';
import '../../utils/mood_style.dart';
import '../../utils/theme.dart';
import '../importance_badge.dart';
import '../mood_icon.dart';

class EditorTitleControls extends StatelessWidget {
  final int selectedMood;
  final int selectedImportance;
  final List<String> selectedTags;
  final ValueChanged<int> onMoodChanged;
  final ValueChanged<int> onImportanceChanged;
  final VoidCallback onEditTags;
  final bool onDark;

  const EditorTitleControls({
    super.key,
    required this.selectedMood,
    this.selectedImportance = 0,
    required this.selectedTags,
    required this.onMoodChanged,
    required this.onImportanceChanged,
    required this.onEditTags,
    this.onDark = false,
  });

  Color _moodColor(int mood) => MoodStyle.colorFor(mood);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final muted = onDark ? Colors.white.withValues(alpha: 0.7) : theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PopupMenuButton<int>(
          tooltip: l10n.mood,
          initialValue: selectedMood,
          padding: EdgeInsets.zero,
          offset: const Offset(0, 36),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          onSelected: (mood) {
            onMoodChanged(mood);
            HapticFeedback.selectionClick();
          },
          itemBuilder: (ctx) => List.generate(5, (i) {
            final mood = i + 1;
            final color = _moodColor(mood);
            return PopupMenuItem(
              value: mood,
              height: 40,
              child: Row(
                children: [
                  MoodIcon(mood: mood, size: MoodIconSizes.editorMenu),
                  const SizedBox(width: 10),
                  Text(
                    _moodLabel(mood, l10n),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selectedMood == mood ? FontWeight.w700 : FontWeight.w500,
                      color: selectedMood == mood ? color : theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            );
          }),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: MoodIcon(
              mood: selectedMood,
              size: MoodIconSizes.editorButton,
              showBackdrop: true,
            ),
          ),
        ),
        const SizedBox(width: 6),
        PopupMenuButton<int>(
          tooltip: l10n.importance,
          initialValue: selectedImportance.clamp(ImportanceStyle.min, ImportanceStyle.max),
          padding: EdgeInsets.zero,
          offset: const Offset(0, 36),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          onSelected: (level) {
            onImportanceChanged(level);
            HapticFeedback.selectionClick();
          },
          itemBuilder: (ctx) => List.generate(ImportanceStyle.max + 1, (i) {
            final color = ImportanceStyle.colorFor(i);
            return PopupMenuItem(
              value: i,
              height: 40,
              child: Row(
                children: [
                  ImportanceBadge(importance: i, size: 18, showWhenNormal: true),
                  const SizedBox(width: 10),
                  Text(
                    l10n.importanceLabel(i),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selectedImportance == i ? FontWeight.w700 : FontWeight.w500,
                      color: selectedImportance == i ? color : theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            );
          }),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: selectedImportance > 0
                    ? ImportanceStyle.colorFor(selectedImportance).withValues(alpha: onDark ? 0.22 : 0.12)
                    : (onDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : theme.colorScheme.surfaceContainerHighest),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: ImportanceBadge(
                  importance: selectedImportance,
                  size: 17,
                  showWhenNormal: true,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: l10n.tagsLabel,
          child: InkWell(
            onTap: onEditTags,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: selectedTags.isNotEmpty
                    ? AppTheme.primaryColor.withValues(alpha: onDark ? 0.25 : 0.12)
                    : (onDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : theme.colorScheme.surfaceContainerHighest),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.sell_outlined,
                    size: 15,
                    color: selectedTags.isNotEmpty
                        ? (onDark ? Colors.white : AppTheme.primaryColor)
                        : muted,
                  ),
                  if (selectedTags.isNotEmpty) ...[
                    const SizedBox(width: 3),
                    Text(
                      '${selectedTags.length}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: onDark ? Colors.white : AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _moodLabel(int mood, AppLocalizations l10n) => l10n.moodLabel(mood);
}

class EditorTagChips extends StatelessWidget {
  final List<String> tags;

  const EditorTagChips({super.key, required this.tags});

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: tags.map((tag) {
          final ci = tags.indexOf(tag) % AppTheme.tagColors.length;
          final c = AppTheme.tagColors[ci];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text('#$tag', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c)),
          );
        }).toList(),
      ),
    );
  }
}
