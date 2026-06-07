import 'package:flutter/material.dart';

Color? parseHexColor(String? hex) {
  if (hex == null) return null;
  if (hex == 'transparent') return Colors.transparent;
  var raw = hex.replaceFirst('#', '');
  if (raw.length == 6) raw = 'FF$raw';
  if (raw.length != 8) return null;
  final val = int.tryParse(raw, radix: 16);
  if (val == null) return null;
  return Color(val);
}

String? colorToHex(Color color) {
  return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
}
