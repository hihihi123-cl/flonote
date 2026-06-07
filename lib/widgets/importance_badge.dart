import 'package:flutter/material.dart';
import '../utils/importance_style.dart';

class ImportanceBadge extends StatelessWidget {
  final int importance;
  final double size;
  final bool showWhenNormal;

  const ImportanceBadge({
    super.key,
    required this.importance,
    this.size = 16,
    this.showWhenNormal = false,
  });

  @override
  Widget build(BuildContext context) {
    if (importance <= 0 && !showWhenNormal) {
      return const SizedBox.shrink();
    }

    final color = ImportanceStyle.colorFor(importance);
    return Icon(
      ImportanceStyle.iconFor(importance),
      size: size,
      color: color,
    );
  }
}
