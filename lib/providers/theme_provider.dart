import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';

class ThemeProvider with ChangeNotifier {
  AppThemeType _themeType = AppThemeType.light;
  bool _showLabelsBelowIcons = true;
  
  AppThemeType get themeType => _themeType;
  bool get showLabelsBelowIcons => _showLabelsBelowIcons;
  
  ThemeData get theme => AppTheme.getTheme(_themeType);
  
  bool get isDarkMode => _themeType == AppThemeType.dark || _themeType == AppThemeType.blackGold;
  
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('themeType') ?? 0;
    _themeType = AppThemeType.values[themeIndex];
    _showLabelsBelowIcons = prefs.getBool('showLabelsBelowIcons') ?? true;
  }
  
  Future<void> setThemeType(AppThemeType type) async {
    if (_themeType == type) return;
    
    _themeType = type;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeType', type.index);
  }
  
  Future<void> setShowLabelsBelowIcons(bool value) async {
    if (_showLabelsBelowIcons == value) return;
    
    _showLabelsBelowIcons = value;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showLabelsBelowIcons', value);
  }
  
  Future<void> setLightTheme() async {
    await setThemeType(AppThemeType.light);
  }
  
  Future<void> setDarkTheme() async {
    await setThemeType(AppThemeType.dark);
  }
  
  Future<void> setBlackGoldTheme() async {
    await setThemeType(AppThemeType.blackGold);
  }
}