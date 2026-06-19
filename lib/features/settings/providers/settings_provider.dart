import 'dart:convert';
import 'package:periphs/core/models/app_settings.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_provider.g.dart';

@riverpod
class Settings extends _$Settings {
  static const _key = 'app_settings';
  late SharedPreferences _prefs;

  @override
  AppSettings build() {
    _init();
    return const AppSettings();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    final jsonString = _prefs.getString(_key);
    if (jsonString != null) {
      state = AppSettings.fromJson(jsonDecode(jsonString));
    }
  }

  Future<void> updateSensitivity(int sensitivity) async {
    state = state.copyWith(sensitivity: sensitivity);
    await _save();
  }

  Future<void> toggleHaptics(bool enabled) async {
    state = state.copyWith(hapticsEnabled: enabled);
    await _save();
  }

  Future<void> setLastDevice(String deviceId) async {
    state = state.copyWith(lastConnectedDeviceId: deviceId);
    await _save();
  }

  Future<void> _save() async {
    await _prefs.setString(_key, jsonEncode(state.toJson()));
  }
}
