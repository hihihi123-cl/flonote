import 'package:flutter/material.dart';
import '../utils/theme.dart';

class CompactTagRow extends StatelessWidget {
  final List<String> tags;
  final int maxVisible;
  final double height;
  final double fontSize;

  const CompactTagRow({
    super.key,
    required this.tags,
    this.maxVisible = 3,
    this.height = 24,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final visible = tags.take(maxVisible).toList();
    final extra = tags.length - visible.length;

    return SizedBox(
      height: height,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            _tagChip(visible[i], tags.indexOf(visible[i]), theme),
          ],
          if (extra > 0) ...[
            const SizedBox(width: 6),
            _moreChip(extra, theme),
          ],
        ],
      ),
    );
  }

  Widget _tagChip(String tag, int colorIndex, ThemeData theme) {
    final color = AppTheme.tagColors[colorIndex % AppTheme.tagColors.length];
    return Container(
      height: height,
      constraints: const BoxConstraints(maxWidth: 88),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Text(
        '#$tag',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _moreChip(int count, ThemeData theme) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
      ),
      child: Text(
        '+$count',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
