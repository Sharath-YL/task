import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const _themeKey = 'pref_theme_dark';
  static const _topicKey = 'pref_last_topic';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get isDarkMode => _prefs.getBool(_themeKey) ?? false;

  Future<void> setDarkMode(bool isDark) async {
    await _prefs.setBool(_themeKey, isDark);
  }

  String get lastTopic => _prefs.getString(_topicKey) ?? '';

  Future<void> saveLastTopic(String topic) async {
    await _prefs.setString(_topicKey, topic);
  }
}
