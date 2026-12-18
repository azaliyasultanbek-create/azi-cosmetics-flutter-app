import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService storage;
  bool isDark;

  ThemeProvider({required this.storage, required this.isDark});

  ThemeMode get themeMode {
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> setDark(bool value) async {
    isDark = value;
    notifyListeners();
    await storage.saveDarkMode(value);
  }
}
