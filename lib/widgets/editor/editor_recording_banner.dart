import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/theme.dart';

class EditorRecordingBanner extends StatelessWidget {
  final Duration duration;
  final VoidCallback onStop;

  const EditorRecordingBanner({
    super.key,
    required this.duration,
    required this.onStop,
  });

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.errorColor.withValues(alpha: 0.06),
        border: Border(
          top: BorderSide(color: AppTheme.errorColor.withValues(alpha: 0.2)),
          bottom: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: AppTheme.errorColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(
            l10n.recording,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.errorColor),
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(duration),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: AppTheme.errorColor.withValues(alpha: 0.8),
            ),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: onStop,
            icon: const Icon(Icons.stop_rounded, size: 16),
            label: Text(l10n.stop),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.errorColor,
              side: BorderSide(color: AppTheme.errorColor.withValues(alpha: 0.4)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}
