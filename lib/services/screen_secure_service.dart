import 'package:flutter/services.dart';

class ScreenSecureService {
  static const _channel = MethodChannel('com.flonote.flonote/screen_secure');

  static Future<void> setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setSecure', enabled);
    } catch (_) {}
  }
}
