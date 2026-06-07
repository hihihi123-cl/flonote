import 'package:flutter/material.dart';

import 'theme.dart';

class MoodStyle {
  MoodStyle._();

  static Color colorFor(int mood) {
    return switch (mood) {
      1 => AppTheme.moodVeryBad,
      2 => AppTheme.moodBad,
      3 => AppTheme.moodNeutral,
      4 => AppTheme.moodGood,
      5 => AppTheme.moodVeryGood,
      _ => AppTheme.moodNeutral,
    };
  }
}

enum MoodSpiritKind { tearCat, poutCat, calmBunny, happyFox, starFairy }

class MoodSpiritTheme {
  const MoodSpiritTheme({
    required this.kind,
    required this.bodyLight,
    required this.bodyMid,
    required this.bodyDeep,
    required this.earColor,
    required this.blush,
    required this.eyeColor,
  });

  final MoodSpiritKind kind;
  final Color bodyLight;
  final Color bodyMid;
  final Color bodyDeep;
  final Color earColor;
  final Color blush;
  final Color eyeColor;

  static MoodSpiritTheme forMood(int mood) {
    return switch (mood) {
      1 => const MoodSpiritTheme(
            kind: MoodSpiritKind.tearCat,
            bodyLight: Color(0xFFE8D4FF),
            bodyMid: Color(0xFFC9A8F5),
            bodyDeep: Color(0xFF9B72D4),
            earColor: Color(0xFFB088E8),
            blush: Color(0xFFFFA8C8),
            eyeColor: Color(0xFF5C3D8C),
          ),
      2 => const MoodSpiritTheme(
            kind: MoodSpiritKind.poutCat,
            bodyLight: Color(0xFFFFDCC8),
            bodyMid: Color(0xFFFFB899),
            bodyDeep: Color(0xFFE8896A),
            earColor: Color(0xFFFFA07A),
            blush: Color(0xFFFF9EB5),
            eyeColor: Color(0xFF8B4518),
          ),
      3 => const MoodSpiritTheme(
            kind: MoodSpiritKind.calmBunny,
            bodyLight: Color(0xFFFFF6D6),
            bodyMid: Color(0xFFFFE89A),
            bodyDeep: Color(0xFFF5CC5C),
            earColor: Color(0xFFFFEDB8),
            blush: Color(0xFFFFB8C8),
            eyeColor: Color(0xFF6B5B3E),
          ),
      4 => const MoodSpiritTheme(
            kind: MoodSpiritKind.happyFox,
            bodyLight: Color(0xFFD4F8E8),
            bodyMid: Color(0xFF8EE4C0),
            bodyDeep: Color(0xFF52C48A),
            earColor: Color(0xFF7AD9AE),
            blush: Color(0xFFFF9EC8),
            eyeColor: Color(0xFF2D6B4F),
          ),
      5 => const MoodSpiritTheme(
            kind: MoodSpiritKind.starFairy,
            bodyLight: Color(0xFFFFE0F5),
            bodyMid: Color(0xFFFFB8E8),
            bodyDeep: Color(0xFFE88FD4),
            earColor: Color(0xFFFFC8F0),
            blush: Color(0xFFFF8EC0),
            eyeColor: Color(0xFF8B3A7A),
          ),
      _ => MoodSpiritTheme.forMood(3),
    };
  }
}
