import 'package:flutter/material.dart';

import '../../core/services/service_locator.dart';
import '../../core/storage/session_manager.dart';

class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel({SessionManager? sessionManager})
    : _sessionManager = sessionManager ?? sl<SessionManager>(),
      _isDarkMode = (sessionManager ?? sl<SessionManager>()).isDarkMode;

  final SessionManager _sessionManager;

  bool _isDarkMode;
  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _sessionManager.setDarkMode(_isDarkMode);
    notifyListeners();
  }
}
