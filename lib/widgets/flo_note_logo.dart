import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/theme.dart';

class FloNoteLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const FloNoteLogo({
    super.key,
    this.size = 40,
    this.showText = false,
  });

  @override
  Widget build(BuildContext context) {
    final themeType = context.watch<ThemeProvider>().themeType;
    final isDark = themeType == AppThemeType.dark;
    final isBlackGold = themeType == AppThemeType.blackGold;

    final icon = _buildIcon(context, isDark, isBlackGold);

    if (showText) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 8),
          Text(
            'FloNote',
            style: TextStyle(
              fontSize: size * 0.45,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: isBlackGold
                  ? AppTheme.goldPrimary
                  : isDark
                      ? Colors.white
                      : const Color(0xFF3B5998),
            ),
          ),
        ],
      );
    }
    return icon;
  }

  Widget _buildIcon(BuildContext context, bool isDark, bool isBlackGold) {
    final iconColor = isBlackGold
        ? AppTheme.goldPrimary
        : isDark
            ? Colors.white70
            : Colors.white;

    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.18),
      child: Image.asset(
        'assets/icon/app_icon_foreground.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              Icons.edit_note_rounded,
              size: size * 0.5,
              color: iconColor,
            ),
          );
        },
      ),
    );
  }
}
