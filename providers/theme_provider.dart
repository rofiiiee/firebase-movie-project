import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _loadTheme(); // Load saved theme preference 
  }

  // Toggle between light and dark modes
  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();

    // Save preference to local storage
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', _isDarkMode);
  }

  // Load theme preference from SharedPreferences
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    // Default to true (dark) if no value is stored
    _isDarkMode = prefs.getBool('is_dark_mode') ?? true;
    notifyListeners();
  }
}
