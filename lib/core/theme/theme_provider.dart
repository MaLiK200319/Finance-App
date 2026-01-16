import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_provider.g.dart';

@riverpod
class ThemeModeController extends _$ThemeModeController {
  static const _boxName = 'settings_box';
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    // We assume the box is opened in main.dart
    final box = Hive.box(_boxName);
    final savedMode = box.get(_key, defaultValue: 'system');
    return _parseMode(savedMode);
  }

  void setMode(ThemeMode mode) {
    state = mode;
    final box = Hive.box(_boxName);
    box.put(_key, mode.name);
  }

  ThemeMode _parseMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
