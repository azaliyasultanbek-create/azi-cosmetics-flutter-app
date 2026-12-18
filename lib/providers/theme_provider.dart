import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Dark / light theme. The saved value is read in `main()` before `runApp`
/// and passed in, so the very first frame already has the right theme.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({
    required StorageService storage,
    required bool isDark,
  })  : _storage = storage,
        _isDark = isDark;

  final StorageService _storage;
  bool _isDark;

  bool get isDark => _isDark;

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDark(bool value) async {
    if (value == _isDark) return;
    _isDark = value;
    notifyListeners();
    await _storage.saveDarkMode(value);
  }
}
