import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/theme.dart';

class EditorFormatBrushBanner extends StatelessWidget {
  final bool sticky;
  final bool canApply;
  final VoidCallback onApply;
  final VoidCallback onCancel;

  const EditorFormatBrushBanner({
    super.key,
    required this.sticky,
    required this.canApply,
    required this.onApply,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final message = sticky ? l10n.formatPainterActiveSticky : l10n.formatPainterActive;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        border: Border(
          top: BorderSide(color: AppTheme.primaryColor.withValues(alpha: 0.22)),
          bottom: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.format_paint_rounded, size: 18, color: AppTheme.primaryColor.withValues(alpha: 0.9)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor.withValues(alpha: 0.95),
                height: 1.3,
              ),
            ),
          ),
          TextButton(
            onPressed: canApply ? onApply : null,
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              disabledForegroundColor: AppTheme.primaryColor.withValues(alpha: 0.35),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(l10n.formatPainterApply, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(l10n.cancel, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
