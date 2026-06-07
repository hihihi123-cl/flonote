import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/theme.dart';
import 'auto_scroll_text.dart';

class LabeledIconButton extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final double width;
  final double iconSize;
  final double labelFontSize;
  final bool? showLabel;
  final String? tooltip;
  final BoxConstraints? compactConstraints;
  final EdgeInsetsGeometry? padding;

  const LabeledIconButton({
    super.key,
    this.icon,
    this.iconWidget,
    required this.label,
    required this.onTap,
    this.active = false,
    this.width = 44,
    this.iconSize = 20,
    this.labelFontSize = 10,
    this.showLabel,
    this.tooltip,
    this.compactConstraints,
    this.padding,
  }) : assert(icon != null || iconWidget != null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final show = showLabel ?? context.watch<ThemeProvider>().showLabelsBelowIcons;
    final color = active ? AppTheme.primaryColor : theme.colorScheme.onSurfaceVariant;
    final labelColor = active
        ? AppTheme.primaryColor
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.75);
    final tip = tooltip ?? label;

    if (!show) {
      return IconButton(
        icon: iconWidget ?? Icon(icon, size: iconSize + 2, color: color),
        onPressed: onTap,
        tooltip: tip,
        visualDensity: VisualDensity.compact,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 8),
        constraints: compactConstraints ?? const BoxConstraints(minWidth: 40, minHeight: 40),
      );
    }

    return Tooltip(
      message: tip,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: width,
            padding: padding ?? const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            decoration: BoxDecoration(
              color: active ? AppTheme.primaryColor.withValues(alpha: 0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                iconWidget ?? Icon(icon, size: iconSize, color: color),
                const SizedBox(height: 2),
                SizedBox(
                  width: width - 4,
                  child: AutoScrollText(
                    text: label,
                    style: TextStyle(
                      fontSize: labelFontSize,
                      height: 1.1,
                      color: labelColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
