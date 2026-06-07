import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/theme.dart';

class EditorEmojiPanel extends StatelessWidget {
  final ValueChanged<String> onEmojiSelected;

  const EditorEmojiPanel({super.key, required this.onEmojiSelected});

  static const List<String> emojiList = [
    '😊', '😄', '🥰', '😆', '🤣', '😂', '🙂', '😇',
    '❤️', '💕', '💖', '💗', '💓', '💘', '💝', '💟',
    '🌟', '✨', '💫', '⭐', '🎉', '🎊', '🎀', '🎁',
    '🐱', '🐶', '🐰', '🐻', '🐼', '🦊', '🐨', '🦋',
    '🍰', '🧁', '🍩', '🍪', '🍓', '🍑', '🍵', '☕',
    '🌸', '🌺', '🌷', '🌹', '🍀', '🌈', '☀️', '🌙',
    '👍', '👏', '🙌', '💪', '🤝', '✌️', '🤞', '👋',
    '💯', '✅', '🔥', '⚡', '🎵', '📌', '📝', '🏷️',
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.emoji_emotions_outlined, size: 18, color: AppTheme.accentColor),
            const SizedBox(width: 8),
            Text(
              l10n.insertEmoji,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 8,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemCount: emojiList.length,
          itemBuilder: (context, index) {
            return Material(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                onTap: () {
                  onEmojiSelected(emojiList[index]);
                  HapticFeedback.lightImpact();
                },
                borderRadius: BorderRadius.circular(8),
                child: Center(child: Text(emojiList[index], style: const TextStyle(fontSize: 22))),
              ),
            );
          },
        ),
      ],
    );
  }
}
