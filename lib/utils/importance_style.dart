import 'package:flutter/material.dart';

class ImportanceStyle {
  ImportanceStyle._();

  static const int min = 0;
  static const int max = 4;

  static Color colorFor(int level) {
    return switch (level.clamp(min, max)) {
      0 => const Color(0xFF90A4AE),
      1 => const Color(0xFF78909C),
      2 => const Color(0xFFFB8C00),
      3 => const Color(0xFFE65100),
      4 => const Color(0xFFD32F2F),
      _ => const Color(0xFF90A4AE),
    };
  }

  static IconData iconFor(int level) {
    return level > 0 ? Icons.flag_rounded : Icons.outlined_flag;
  }
}
