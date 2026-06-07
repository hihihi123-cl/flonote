import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider with ChangeNotifier {
  Locale _locale = const Locale('zh');
  
  Locale get locale => _locale;
  
  static const _supportedCodes = ['zh', 'en', 'ru'];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('languageCode') ?? 'zh';
    _locale = Locale(_supportedCodes.contains(languageCode) ? languageCode : 'zh');
  }
  
  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    
    _locale = locale;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
  }
  
  Future<void> toggleLocale() async {
    final code = _locale.languageCode;
    final next = switch (code) {
      'zh' => const Locale('en'),
      'en' => const Locale('ru'),
      _ => const Locale('zh'),
    };
    await setLocale(next);
  }
}