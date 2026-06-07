import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

class EditorSelectionHint extends StatelessWidget {
  final bool visible;
  final VoidCallback? onDismiss;

  const EditorSelectionHint({
    super.key,
    required this.visible,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: visible
          ? Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.touch_app_outlined, size: 16, color: Colors.orange.shade800),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.selectTextFirst,
                      style: TextStyle(fontSize: 12, color: Colors.orange.shade900, height: 1.3),
                    ),
                  ),
                  if (onDismiss != null)
                    IconButton(
                      onPressed: onDismiss,
                      icon: Icon(Icons.close_rounded, size: 16, color: Colors.orange.shade700),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}
