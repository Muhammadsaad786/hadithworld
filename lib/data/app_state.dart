import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight app-wide state: theme mode, font size, bookmarks, search history.
/// Persisted via SharedPreferences — no external state management library needed.
class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  static const _kTheme = 'pref_theme_mode';
  static const _kArabicFontSize = 'pref_arabic_font';
  static const _kEnglishFontSize = 'pref_english_font';
  static const _kShowArabic = 'pref_show_arabic';
  static const _kShowEnglish = 'pref_show_english';
  static const _kBookmarks = 'pref_bookmarks';
  static const _kSearchHistory = 'pref_search_history';

  final SharedPreferences _prefs;

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppState._(prefs);
  }

  /// 'system' | 'light' | 'dark'
  String get themeMode => _prefs.getString(_kTheme) ?? 'system';
  set themeMode(String v) {
    _prefs.setString(_kTheme, v);
    notifyListeners();
  }

  double get arabicFontSize => _prefs.getDouble(_kArabicFontSize) ?? 22.0;
  set arabicFontSize(double v) {
    _prefs.setDouble(_kArabicFontSize, v);
    notifyListeners();
  }

  double get englishFontSize => _prefs.getDouble(_kEnglishFontSize) ?? 16.0;
  set englishFontSize(double v) {
    _prefs.setDouble(_kEnglishFontSize, v);
    notifyListeners();
  }

  bool get showArabic => _prefs.getBool(_kShowArabic) ?? true;
  set showArabic(bool v) {
    _prefs.setBool(_kShowArabic, v);
    notifyListeners();
  }

  bool get showEnglish => _prefs.getBool(_kShowEnglish) ?? true;
  set showEnglish(bool v) {
    _prefs.setBool(_kShowEnglish, v);
    notifyListeners();
  }

  List<int> get bookmarks =>
      (_prefs.getStringList(_kBookmarks) ?? const []).map(int.parse).toList();

  bool isBookmarked(int hadithId) => bookmarks.contains(hadithId);

  void toggleBookmark(int hadithId) {
    final current = bookmarks;
    if (current.contains(hadithId)) {
      current.remove(hadithId);
    } else {
      current.insert(0, hadithId);
    }
    _prefs.setStringList(_kBookmarks, current.map((e) => e.toString()).toList());
    notifyListeners();
  }

  List<String> get searchHistory => _prefs.getStringList(_kSearchHistory) ?? const [];

  void pushSearchQuery(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    final history = [...searchHistory]..removeWhere((e) => e.toLowerCase() == q.toLowerCase());
    history.insert(0, q);
    if (history.length > 10) history.removeRange(10, history.length);
    _prefs.setStringList(_kSearchHistory, history);
    notifyListeners();
  }

  void clearSearchHistory() {
    _prefs.remove(_kSearchHistory);
    notifyListeners();
  }
}
