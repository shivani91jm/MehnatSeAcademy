import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppThemeController extends GetxController {
  AppThemeController(this._preferences, {required ThemeMode initialMode})
      : themeMode = initialMode.obs;

  final SharedPreferences _preferences;
  final Rx<ThemeMode> themeMode;

  Future<void> setDarkMode(bool enabled) async {
    final mode = enabled ? ThemeMode.dark : ThemeMode.light;
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    await _preferences.setString('appearance_mode', enabled ? 'dark' : 'light');
  }

  bool get isDarkMode => themeMode.value == ThemeMode.dark;
}
